from flask import Flask, render_template, request, redirect, url_for, session, flash, jsonify, g
from flask_cors import CORS
import mysql.connector
from mysql.connector import Error
from datetime import datetime
import traceback
import hashlib
import secrets

app = Flask(__name__)
app.secret_key = secrets.token_hex(16)  # Generate a random secret key
CORS(app)

# Database configuration for different user roles
DB_CONFIGS = {
    'admin': {
        'host': 'localhost',
        'user': 'ssa_admin',
        'password': 'Admin@123',
        'database': 'SSA_Database'
    },
    'clerk': {
        'host': 'localhost',
        'user': 'ssa_clerk',
        'password': 'Clerk@123',
        'database': 'SSA_Database'
    },
    'viewer': {
        'host': 'localhost',
        'user': 'ssa_viewer',
        'password': 'Viewer@123',
        'database': 'SSA_Database'
    },
    'benefits': {
        'host': 'localhost',
        'user': 'benefits_processor',
        'password': 'Benefits@123',
        'database': 'SSA_Database'
    }
}

# User roles and their permissions
USER_ROLES = {
    'admin': {
        'name': 'Administrator',
        'permissions': ['all'],
        'description': 'Full system access'
    },
    'clerk': {
        'name': 'Clerk',
        'permissions': ['person_read', 'person_write', 'employment_read', 'employment_write'],
        'description': 'Person and employment record management'
    },
    'viewer': {
        'name': 'Viewer',
        'permissions': ['read_all', 'person_read', 'benefits_read', 'employment_read'],
        'description': 'Read-only access to all data'
    },
    'benefits': {
        'name': 'Benefits Processor',
        'permissions': ['benefits_read', 'benefits_write', 'person_read'],
        'description': 'Benefits processing and person lookup'
    }
}

def get_db_connection(role='admin'):
    """Get database connection based on user role"""
    try:
        config = DB_CONFIGS.get(role, DB_CONFIGS['admin'])
        connection = mysql.connector.connect(**config)
        return connection
    except Error as e:
        print(f"Database connection error: {e}")
        return None

def execute_query(query, params=None, fetch=True, role='admin'):
    """Execute query with role-based database connection"""
    connection = get_db_connection(role)
    if not connection:
        return None, "Database connection failed"
    
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(query, params or ())
        
        if fetch:
            result = cursor.fetchall()
            return result, None
        else:
            connection.commit()
            return cursor.lastrowid, None
    except Error as e:
        connection.rollback()
        return None, str(e)
    finally:
        cursor.close()
        connection.close()

def execute_stored_procedure(query, params=None, role='admin'):
    """Execute stored procedure and handle multiple result sets"""
    connection = get_db_connection(role)
    if not connection:
        return None, "Database connection failed"
    
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(query, params or ())
        
        # Handle multiple result sets from stored procedures
        results = []
        while True:
            try:
                result = cursor.fetchall()
                if result:
                    results.append(result)
                if not cursor.nextset():
                    break
            except:
                break
        
        return results, None
    except Error as e:
        connection.rollback()
        return None, str(e)
    finally:
        cursor.close()
        connection.close()

from functools import wraps

def login_required(f):
    """Decorator to require login"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_role' not in session:
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function

def role_required(required_permission):
    """Decorator to require specific role permission"""
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if 'user_role' not in session:
                return redirect(url_for('login'))
            
            user_role = session['user_role']
            user_permissions = USER_ROLES[user_role]['permissions']
            
            if 'all' not in user_permissions and required_permission not in user_permissions:
                flash('You do not have permission to access this page.', 'error')
                return redirect(url_for('dashboard'))
            
            return f(*args, **kwargs)
        return decorated_function
    return decorator

# ===================================================================
# AUTHENTICATION ROUTES
# ===================================================================

@app.route('/')
def index():
    """Redirect to login or dashboard"""
    if 'user_role' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    """User login"""
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        
        # Simple role-based authentication
        if username == 'admin' and password == 'admin123':
            session['user_role'] = 'admin'
            session['username'] = 'Administrator'
            flash('Welcome, Administrator!', 'success')
            return redirect(url_for('dashboard'))
        elif username == 'clerk' and password == 'clerk123':
            session['user_role'] = 'clerk'
            session['username'] = 'Clerk User'
            flash('Welcome, Clerk!', 'success')
            return redirect(url_for('dashboard'))
        elif username == 'viewer' and password == 'viewer123':
            session['user_role'] = 'viewer'
            session['username'] = 'Viewer User'
            flash('Welcome, Viewer!', 'success')
            return redirect(url_for('dashboard'))
        elif username == 'benefits' and password == 'benefits123':
            session['user_role'] = 'benefits'
            session['username'] = 'Benefits Processor'
            flash('Welcome, Benefits Processor!', 'success')
            return redirect(url_for('dashboard'))
        else:
            flash('Invalid username or password', 'error')
    
    return render_template('login.html')

@app.route('/logout')
def logout():
    """User logout"""
    session.clear()
    flash('You have been logged out successfully', 'info')
    return redirect(url_for('login'))

# ===================================================================
# DASHBOARD ROUTES
# ===================================================================

@app.route('/dashboard')
@login_required
def dashboard():
    """Main dashboard - role-specific"""
    user_role = session['user_role']
    
    # Get role-specific data
    stats = {}
    if user_role in ['admin', 'viewer']:
        stats = get_dashboard_stats(user_role)
    
    return render_template('dashboard.html', 
                         stats=stats)

# ===================================================================
# PERSON MANAGEMENT ROUTES
# ===================================================================

@app.route('/persons')
@login_required
@role_required('person_read')
def persons():
    """View all persons"""
    user_role = session['user_role']
    query = """
        SELECT p.*, s.Office_Location, s.Region_Code
        FROM PERSON p
        JOIN SSA s ON p.Office_ID = s.Office_ID
        ORDER BY p.SSN
    """
    persons, error = execute_query(query, role=user_role)
    if error:
        flash(f'Error fetching persons: {error}', 'error')
        persons = []
    
    return render_template('persons.html', persons=persons, user_role=user_role)

@app.route('/person/<ssn>')
@login_required
@role_required('person_read')
def person_detail(ssn):
    """View person details"""
    user_role = session['user_role']
    
    # Get person details
    query = """
        SELECT p.*, s.Office_Location, s.Region_Code
        FROM PERSON p
        JOIN SSA s ON p.Office_ID = s.Office_ID
        WHERE p.SSN = %s
    """
    person, error = execute_query(query, (ssn,), role=user_role)
    if error or not person:
        flash('Person not found', 'error')
        return redirect(url_for('persons'))
    
    person = person[0]
    
    # Get additional data based on permissions
    employment_data = []
    benefits_data = []
    payment_data = []
    
    if user_role in ['admin', 'viewer']:
        # Get employment records
        emp_query = """
            SELECT er.*, e.Company_Name, e.Industry_Type
            FROM EMPLOYMENT_RECORD er
            JOIN EMPLOYER e ON er.Employer_ID = e.Employer_ID
            WHERE er.SSN = %s
            ORDER BY er.Year DESC, er.Quarter DESC
        """
        employment_data, _ = execute_query(emp_query, (ssn,), role=user_role)
        
        # Get benefits
        benefits_query = """
            SELECT b.*, s.Office_Location
            FROM BENEFITS_RECORD b
            JOIN SSA s ON b.Office_ID = s.Office_ID
            WHERE b.SSN = %s
            ORDER BY b.Start_Date DESC
        """
        benefits_data, _ = execute_query(benefits_query, (ssn,), role=user_role)
        
        # Get payment records
        payment_query = """
            SELECT pcr.*, e.Company_Name
            FROM PAYMENT_CONTRIBUTION_RECORD pcr
            JOIN EMPLOYER e ON pcr.Employer_ID = e.Employer_ID
            WHERE pcr.SSN = %s
            ORDER BY pcr.Payment_Date DESC
        """
        payment_data, _ = execute_query(payment_query, (ssn,), role=user_role)
    
    return render_template('person_detail.html', 
                         person=person, 
                         employment_data=employment_data,
                         benefits_data=benefits_data,
                         payment_data=payment_data,
                         user_role=user_role)

@app.route('/person/<ssn>/update', methods=['POST'])
@login_required
@role_required('person_write')
def update_person(ssn):
    """Update person information via AJAX"""
    try:
        data = request.get_json()
        user_role = session['user_role']
        
        # Validate required fields
        required_fields = ['first_name', 'last_name']
        for field in required_fields:
            if not data.get(field):
                return jsonify({'success': False, 'error': f'{field.replace("_", " ").title()} is required'}), 400
        
        # Update query
        query = """
            UPDATE PERSON 
            SET First_Name = %s, 
                Middle_Name = %s, 
                Last_Name = %s, 
                Phone_Number = %s, 
                Current_Address = %s
            WHERE SSN = %s
        """
        params = (
            data['first_name'],
            data.get('middle_name') or None,
            data['last_name'],
            data.get('phone_number') or None,
            data.get('current_address') or None,
            ssn
        )
        
        result, error = execute_query(query, params, fetch=False, role=user_role)
        if error:
            return jsonify({'success': False, 'error': f'Database error: {error}'}), 500
        
        return jsonify({'success': True, 'message': 'Person updated successfully'})
    
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/person/create', methods=['GET', 'POST'])
@login_required
@role_required('person_write')
def create_person():
    """Create new person"""
    if request.method == 'POST':
        user_role = session['user_role']
        data = request.form
        
        query = """
            INSERT INTO PERSON 
            (SSN, First_Name, Middle_Name, Last_Name, Date_of_Birth, 
             Phone_Number, Current_Address, Gender, Status, Office_ID)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        params = (
            data['ssn'], data['first_name'], data.get('middle_name'),
            data['last_name'], data['dob'], data.get('phone'),
            data.get('address'), data['gender'], 'Active', data['office_id']
        )
        
        result, error = execute_query(query, params, fetch=False, role=user_role)
        if error:
            flash(f'Error creating person: {error}', 'error')
        else:
            flash('Person created successfully!', 'success')
            return redirect(url_for('person_detail', ssn=data['ssn']))
    
    # Get SSA offices for dropdown
    offices, _ = execute_query("SELECT * FROM SSA ORDER BY Region_Code", role=session['user_role'])
    return render_template('create_person.html', offices=offices)

# ===================================================================
# BENEFITS MANAGEMENT ROUTES
# ===================================================================

@app.route('/benefits')
@login_required
@role_required('benefits_read')
def benefits():
    """View all benefits"""
    user_role = session['user_role']
    query = """
        SELECT b.*, p.First_Name, p.Last_Name, s.Office_Location
        FROM BENEFITS_RECORD b
        JOIN PERSON p ON b.SSN = p.SSN
        JOIN SSA s ON b.Office_ID = s.Office_ID
        ORDER BY b.Benefit_ID DESC
    """
    benefits, error = execute_query(query, role=user_role)
    if error:
        flash(f'Error fetching benefits: {error}', 'error')
        benefits = []
    
    return render_template('benefits.html', benefits=benefits, user_role=user_role)

@app.route('/benefit/create', methods=['GET', 'POST'])
@login_required
@role_required('benefits_write')
def create_benefit():
    """Create new benefit"""
    if request.method == 'POST':
        user_role = session['user_role']
        data = request.form
        
        query = """
            INSERT INTO BENEFITS_RECORD 
            (SSN, Start_Date, End_Date, Monthly_Amount, Status, Benefit_Type, Office_ID)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """
        params = (
            data['ssn'], data['start_date'], data.get('end_date'),
            data['monthly_amount'], data.get('status', 'Active'),
            data['benefit_type'], data['office_id']
        )
        
        result, error = execute_query(query, params, fetch=False, role=user_role)
        if error:
            flash(f'Error creating benefit: {error}', 'error')
        else:
            flash('Benefit created successfully!', 'success')
            return redirect(url_for('benefits'))
    
    # Get SSA offices for dropdown
    offices, _ = execute_query("SELECT * FROM SSA ORDER BY Region_Code", role=session['user_role'])
    return render_template('create_benefit.html', offices=offices)

# ===================================================================
# EMPLOYMENT MANAGEMENT ROUTES
# ===================================================================

@app.route('/employment')
@login_required
@role_required('employment_read')
def employment():
    """View employment records"""
    user_role = session['user_role']
    query = """
        SELECT er.*, p.First_Name, p.Last_Name, e.Company_Name, e.Industry_Type
        FROM EMPLOYMENT_RECORD er
        JOIN PERSON p ON er.SSN = p.SSN
        JOIN EMPLOYER e ON er.Employer_ID = e.Employer_ID
        ORDER BY er.Year DESC, er.Quarter DESC
    """
    employment, error = execute_query(query, role=user_role)
    if error:
        flash(f'Error fetching employment records: {error}', 'error')
        employment = []
    
    return render_template('employment.html', employment=employment, user_role=user_role)

# ===================================================================
# REPORTS AND ANALYTICS
# ===================================================================

@app.route('/reports')
@login_required
@role_required('read_all')
def reports():
    """Reports and analytics"""
    user_role = session['user_role']
    
    # Get various reports
    reports = {}
    
    # Active persons by office
    query = """
        SELECT s.Office_Location, COUNT(*) as count
        FROM PERSON p
        JOIN SSA s ON p.Office_ID = s.Office_ID
        WHERE p.Status = 'Active'
        GROUP BY s.Office_ID, s.Office_Location
        ORDER BY count DESC
    """
    reports['persons_by_office'], _ = execute_query(query, role=user_role)
    
    # Benefits by type
    query = """
        SELECT Benefit_Type, COUNT(*) as count, SUM(Monthly_Amount) as total_amount
        FROM BENEFITS_RECORD
        WHERE Status = 'Active'
        GROUP BY Benefit_Type
    """
    reports['benefits_by_type'], _ = execute_query(query, role=user_role)
    
    # Top employers by contribution
    query = """
        SELECT e.Company_Name, COUNT(pcr.Payment_ID) as payment_count,
               SUM(pcr.Employer_Contribution) as total_contribution
        FROM EMPLOYER e
        JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON e.Employer_ID = pcr.Employer_ID
        GROUP BY e.Employer_ID
        ORDER BY total_contribution DESC
        LIMIT 10
    """
    reports['top_employers'], _ = execute_query(query, role=user_role)
    
    return render_template('reports.html', reports=reports, user_role=user_role)

# ===================================================================
# SQL COMMAND RUNNER
# ===================================================================

@app.route('/sql-runner')
@login_required
@role_required('all')  # Only admin can access SQL runner
def sql_runner():
    """SQL Command Runner interface"""
    return render_template('sql_runner.html')

@app.route('/api/execute-sql', methods=['POST'])
@login_required
@role_required('all')  # Only admin can execute SQL
def execute_sql():
    """Execute SQL command via API"""
    try:
        data = request.get_json()
        sql_query = data.get('query', '').strip()
        
        if not sql_query:
            return jsonify({'error': 'No query provided'}), 400
        
        user_role = session['user_role']
        
        # Check if it's a stored procedure call
        is_procedure = sql_query.upper().startswith('CALL')
        
        # Determine if it's a SELECT query or modification query
        is_select = sql_query.upper().startswith('SELECT') or sql_query.upper().startswith('SHOW') or sql_query.upper().startswith('DESCRIBE')
        
        if is_procedure:
            # Handle stored procedure calls
            result, error = execute_stored_procedure(sql_query, role=user_role)
            if error:
                return jsonify({'error': error}), 400
            
            # Format results for display
            formatted_results = []
            for i, result_set in enumerate(result):
                if result_set:
                    formatted_results.append({
                        'title': f'Result Set {i + 1}',
                        'data': result_set
                    })
            
            return jsonify({
                'success': True, 
                'data': formatted_results, 
                'type': 'procedure',
                'message': f'Stored procedure executed successfully. Returned {len(formatted_results)} result set(s).'
            })
        elif is_select:
            result, error = execute_query(sql_query, role=user_role)
            if error:
                return jsonify({'error': error}), 400
            return jsonify({'success': True, 'data': result, 'type': 'select'})
        else:
            # For INSERT, UPDATE, DELETE, etc.
            result, error = execute_query(sql_query, fetch=False, role=user_role)
            if error:
                return jsonify({'error': error}), 400
            return jsonify({'success': True, 'message': f'Query executed successfully. Affected rows/ID: {result}', 'type': 'modify'})
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500

# ===================================================================
# EXPORT FUNCTIONALITY
# ===================================================================

@app.route('/export/reports/<format>')
@login_required
@role_required('read_all')
def export_reports(format):
    """Export reports in various formats"""
    try:
        user_role = session['user_role']
        
        # Get all report data
        reports_data = {}
        
        # Active persons by office
        query1 = """
            SELECT s.Office_Location, COUNT(*) as count
            FROM PERSON p
            JOIN SSA s ON p.Office_ID = s.Office_ID
            WHERE p.Status = 'Active'
            GROUP BY s.Office_ID, s.Office_Location
            ORDER BY count DESC
        """
        reports_data['persons_by_office'], _ = execute_query(query1, role=user_role)
        
        # Benefits by type
        query2 = """
            SELECT Benefit_Type, COUNT(*) as count, SUM(Monthly_Amount) as total_amount
            FROM BENEFITS_RECORD
            WHERE Status = 'Active'
            GROUP BY Benefit_Type
        """
        reports_data['benefits_by_type'], _ = execute_query(query2, role=user_role)
        
        # Top employers
        query3 = """
            SELECT e.Company_Name, COUNT(pcr.Payment_ID) as payment_count,
                   SUM(pcr.Employer_Contribution) as total_contribution
            FROM EMPLOYER e
            JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON e.Employer_ID = pcr.Employer_ID
            GROUP BY e.Employer_ID
            ORDER BY total_contribution DESC
            LIMIT 10
        """
        reports_data['top_employers'], _ = execute_query(query3, role=user_role)
        
        if format.lower() == 'csv':
            return export_to_csv(reports_data)
        elif format.lower() == 'excel':
            return export_to_excel(reports_data)
        elif format.lower() == 'pdf':
            print(f"PDF export requested. Data keys: {reports_data.keys()}")
            return export_to_pdf(reports_data)
        else:
            flash('Invalid export format', 'error')
            return redirect(url_for('reports'))
            
    except Exception as e:
        flash(f'Export failed: {str(e)}', 'error')
        return redirect(url_for('reports'))

def export_to_csv(reports_data):
    """Export reports to CSV format"""
    import csv
    from io import StringIO
    
    output = StringIO()
    writer = csv.writer(output)
    
    # Write header
    writer.writerow(['SSA Database Reports Export'])
    writer.writerow(['Generated on:', datetime.now().strftime('%Y-%m-%d %H:%M:%S')])
    writer.writerow([])
    
    # Persons by Office
    writer.writerow(['ACTIVE PERSONS BY OFFICE'])
    writer.writerow(['Office Location', 'Person Count'])
    for office in reports_data.get('persons_by_office', []):
        writer.writerow([office['Office_Location'], office['count']])
    writer.writerow([])
    
    # Benefits by Type
    writer.writerow(['BENEFITS BY TYPE'])
    writer.writerow(['Benefit Type', 'Count', 'Total Amount'])
    for benefit in reports_data.get('benefits_by_type', []):
        writer.writerow([benefit['Benefit_Type'], benefit['count'], benefit['total_amount']])
    writer.writerow([])
    
    # Top Employers
    writer.writerow(['TOP EMPLOYERS BY CONTRIBUTION'])
    writer.writerow(['Company Name', 'Payment Count', 'Total Contribution'])
    for employer in reports_data.get('top_employers', []):
        writer.writerow([employer['Company_Name'], employer['payment_count'], employer['total_contribution']])
    
    # Create response
    from flask import Response
    output.seek(0)
    return Response(
        output.getvalue(),
        mimetype='text/csv',
        headers={'Content-Disposition': f'attachment; filename=ssa_reports_{datetime.now().strftime("%Y%m%d_%H%M%S")}.csv'}
    )

def export_to_excel(reports_data):
    """Export reports to Excel format"""
    try:
        import pandas as pd
        from io import BytesIO
        
        # Create Excel writer
        output = BytesIO()
        with pd.ExcelWriter(output, engine='openpyxl') as writer:
            
            # Persons by Office sheet
            if reports_data.get('persons_by_office'):
                df1 = pd.DataFrame(reports_data['persons_by_office'])
                df1.to_excel(writer, sheet_name='Persons by Office', index=False)
            
            # Benefits by Type sheet
            if reports_data.get('benefits_by_type'):
                df2 = pd.DataFrame(reports_data['benefits_by_type'])
                df2.to_excel(writer, sheet_name='Benefits by Type', index=False)
            
            # Top Employers sheet
            if reports_data.get('top_employers'):
                df3 = pd.DataFrame(reports_data['top_employers'])
                df3.to_excel(writer, sheet_name='Top Employers', index=False)
        
        output.seek(0)
        from flask import Response
        return Response(
            output.getvalue(),
            mimetype='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            headers={'Content-Disposition': f'attachment; filename=ssa_reports_{datetime.now().strftime("%Y%m%d_%H%M%S")}.xlsx'}
        )
        
    except ImportError:
        # Fallback to CSV if pandas/openpyxl not available
        flash('Excel export requires additional libraries. Downloading as CSV instead.', 'info')
        return export_to_csv(reports_data)

def export_to_pdf(reports_data):
    """Export reports to PDF format"""
    try:
        from reportlab.lib.pagesizes import letter, A4
        from reportlab.platypus import SimpleDocTemplate, Table, TableStyle, Paragraph, Spacer
        from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
        from reportlab.lib import colors
        from io import BytesIO
        
        # Create PDF buffer
        buffer = BytesIO()
        doc = SimpleDocTemplate(buffer, pagesize=A4)
        styles = getSampleStyleSheet()
        story = []
        
        # Title
        title_style = ParagraphStyle(
            'CustomTitle',
            parent=styles['Heading1'],
            fontSize=24,
            spaceAfter=30,
            alignment=1  # Center alignment
        )
        story.append(Paragraph("SSA Database Reports", title_style))
        story.append(Paragraph(f"Generated on: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}", styles['Normal']))
        story.append(Spacer(1, 20))
        
        # Persons by Office
        story.append(Paragraph("Active Persons by Office", styles['Heading2']))
        persons_data = reports_data.get('persons_by_office', [])
        if persons_data and len(persons_data) > 0:
            data = [['Office Location', 'Person Count']]
            for office in persons_data:
                if office and 'Office_Location' in office and 'count' in office:
                    data.append([str(office['Office_Location']), str(office['count'])])
            
            if len(data) > 1:  # More than just header
                table = Table(data)
                table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
                    ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
                    ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                    ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                    ('FONTSIZE', (0, 0), (-1, 0), 14),
                    ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
                    ('BACKGROUND', (0, 1), (-1, -1), colors.beige),
                    ('GRID', (0, 0), (-1, -1), 1, colors.black)
                ]))
                story.append(table)
            else:
                story.append(Paragraph("No data available", styles['Normal']))
        else:
            story.append(Paragraph("No data available", styles['Normal']))
        story.append(Spacer(1, 20))
        
        # Benefits by Type
        story.append(Paragraph("Benefits by Type", styles['Heading2']))
        benefits_data = reports_data.get('benefits_by_type', [])
        if benefits_data and len(benefits_data) > 0:
            data = [['Benefit Type', 'Count', 'Total Amount']]
            for benefit in benefits_data:
                if benefit and 'Benefit_Type' in benefit and 'count' in benefit:
                    # Use Rs. instead of ₹ symbol to avoid encoding issues
                    amount = benefit.get('total_amount', 0) or 0
                    data.append([str(benefit['Benefit_Type']), str(benefit['count']), f"Rs. {amount:,.2f}"])
            
            if len(data) > 1:  # More than just header
                table = Table(data)
                table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
                    ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
                    ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                    ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                    ('FONTSIZE', (0, 0), (-1, 0), 14),
                    ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
                    ('BACKGROUND', (0, 1), (-1, -1), colors.beige),
                    ('GRID', (0, 0), (-1, -1), 1, colors.black)
                ]))
                story.append(table)
            else:
                story.append(Paragraph("No data available", styles['Normal']))
        else:
            story.append(Paragraph("No data available", styles['Normal']))
        story.append(Spacer(1, 20))
        
        # Top Employers
        story.append(Paragraph("Top Employers by Contribution", styles['Heading2']))
        employers_data = reports_data.get('top_employers', [])
        if employers_data and len(employers_data) > 0:
            data = [['Company Name', 'Payment Count', 'Total Contribution']]
            for employer in employers_data:
                if employer and 'Company_Name' in employer and 'payment_count' in employer:
                    # Use Rs. instead of ₹ symbol to avoid encoding issues
                    contribution = employer.get('total_contribution', 0) or 0
                    data.append([str(employer['Company_Name']), str(employer['payment_count']), f"Rs. {contribution:,.2f}"])
            
            if len(data) > 1:  # More than just header
                table = Table(data)
                table.setStyle(TableStyle([
                    ('BACKGROUND', (0, 0), (-1, 0), colors.grey),
                    ('TEXTCOLOR', (0, 0), (-1, 0), colors.whitesmoke),
                    ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
                    ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
                    ('FONTSIZE', (0, 0), (-1, 0), 14),
                    ('BOTTOMPADDING', (0, 0), (-1, 0), 12),
                    ('BACKGROUND', (0, 1), (-1, -1), colors.beige),
                    ('GRID', (0, 0), (-1, -1), 1, colors.black)
                ]))
                story.append(table)
            else:
                story.append(Paragraph("No data available", styles['Normal']))
        else:
            story.append(Paragraph("No data available", styles['Normal']))
        
        # Build PDF
        doc.build(story)
        buffer.seek(0)
        
        from flask import Response
        return Response(
            buffer.getvalue(),
            mimetype='application/pdf',
            headers={'Content-Disposition': f'attachment; filename=ssa_reports_{datetime.now().strftime("%Y%m%d_%H%M%S")}.pdf'}
        )
        
    except ImportError as e:
        # Fallback to CSV if reportlab not available
        print(f"ImportError in PDF export: {e}")
        flash('PDF export requires additional libraries. Downloading as CSV instead.', 'info')
        return export_to_csv(reports_data)
    except Exception as e:
        # Catch any other errors and show them
        print(f"Error in PDF export: {e}")
        flash(f'PDF export failed: {str(e)}. Downloading as CSV instead.', 'error')
        return export_to_csv(reports_data)

# ===================================================================
# API ENDPOINTS FOR CHARTS
# ===================================================================

@app.route('/api/chart/benefits-distribution')
@login_required
@role_required('read_all')
def api_benefits_distribution():
    """API endpoint for benefits distribution pie chart"""
    user_role = session['user_role']
    query = """
        SELECT Benefit_Type, COUNT(*) as count
        FROM BENEFITS_RECORD
        WHERE Status = 'Active'
        GROUP BY Benefit_Type
    """
    result, error = execute_query(query, role=user_role)
    if error:
        return jsonify({'error': error}), 500
    
    return jsonify(result)

@app.route('/api/chart/monthly-trends')
@login_required
@role_required('read_all')
def api_monthly_trends():
    """API endpoint for monthly payout trends line chart"""
    user_role = session['user_role']
    months = request.args.get('months', 12, type=int)
    
    query = """
        SELECT 
            DATE_FORMAT(pcr.Payment_Date, %s) as month,
            SUM(pcr.Employer_Contribution + pcr.Medicare_Tax_Amount + pcr.Social_Security_Tax_Amount) as total_amount
        FROM PAYMENT_CONTRIBUTION_RECORD pcr
        WHERE pcr.Payment_Date >= (
            SELECT DATE_SUB(MAX(Payment_Date), INTERVAL %s MONTH) 
            FROM PAYMENT_CONTRIBUTION_RECORD
        )
        GROUP BY DATE_FORMAT(pcr.Payment_Date, %s)
        ORDER BY month
    """
    result, error = execute_query(query, ('%Y-%m', months, '%Y-%m'), role=user_role)
    if error:
        return jsonify({'error': error}), 500
    
    return jsonify(result)

@app.route('/api/chart/top-employers')
@login_required
@role_required('read_all')
def api_top_employers():
    """API endpoint for top employers bar chart"""
    user_role = session['user_role']
    query = """
        SELECT 
            e.Company_Name,
            SUM(pcr.Employer_Contribution) as total_contribution
        FROM EMPLOYER e
        JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON e.Employer_ID = pcr.Employer_ID
        GROUP BY e.Employer_ID, e.Company_Name
        ORDER BY total_contribution DESC
        LIMIT 5
    """
    result, error = execute_query(query, role=user_role)
    if error:
        return jsonify({'error': error}), 500
    
    return jsonify(result)

@app.route('/api/chart/benefits-status')
@login_required
@role_required('read_all')
def api_benefits_status():
    """API endpoint for active vs inactive benefits doughnut chart"""
    user_role = session['user_role']
    query = """
        SELECT 
            CASE 
                WHEN Status = 'Active' THEN 'Active'
                ELSE 'Inactive'
            END as status,
            COUNT(*) as count
        FROM BENEFITS_RECORD
        GROUP BY 
            CASE 
                WHEN Status = 'Active' THEN 'Active'
                ELSE 'Inactive'
            END
    """
    result, error = execute_query(query, role=user_role)
    if error:
        return jsonify({'error': error}), 500
    
    return jsonify(result)

# ===================================================================
# HELPER FUNCTIONS
# ===================================================================

def get_dashboard_stats(user_role):
    """Get dashboard statistics based on user role"""
    stats = {}
    
    if user_role in ['admin', 'viewer']:
        queries = {
            'total_persons': "SELECT COUNT(*) as count FROM PERSON WHERE Status = 'Active'",
            'active_benefits': "SELECT COUNT(*) as count FROM BENEFITS_RECORD WHERE Status = 'Active'",
            'total_employers': "SELECT COUNT(*) as count FROM EMPLOYER",
            'monthly_payout': "SELECT SUM(Monthly_Amount) as total FROM BENEFITS_RECORD WHERE Status = 'Active'"
        }
        
        for key, query in queries.items():
            result, error = execute_query(query, role=user_role)
            if not error and result:
                stats[key] = result[0]['count'] if 'count' in result[0] else result[0].get('total', 0)
    
    return stats

# ===================================================================
# ERROR HANDLERS
# ===================================================================

@app.before_request
def inject_user_info():
    """Inject user information into all templates"""
    if 'user_role' in session:
        g.user_role = session['user_role']
        g.user_info = USER_ROLES[session['user_role']]
        g.username = session['username']
    else:
        g.user_role = None
        g.user_info = None
        g.username = None

@app.errorhandler(404)
def not_found(error):
    return render_template('error.html', 
                         error_code=404, 
                         error_message="Page not found"), 404

@app.errorhandler(500)
def internal_error(error):
    return render_template('error.html', 
                         error_code=500, 
                         error_message="Internal server error"), 500

# ===================================================================
# RUN SERVER
# ===================================================================

if __name__ == '__main__':
    print("=" * 60)
    print("SSA Database Management System - Role-Based Access")
    print("=" * 60)
    print("Available User Accounts:")
    print("  Admin:     username=admin,     password=admin123")
    print("  Clerk:     username=clerk,     password=clerk123")
    print("  Viewer:    username=viewer,    password=viewer123")
    print("  Benefits:  username=benefits,  password=benefits123")
    print("=" * 60)
    print("Server running on: http://localhost:5001")
    print("=" * 60)
    
    app.run(debug=True, port=5001)
