from flask import Flask, render_template, request
import mysql.connector
import os
from dotenv import load_dotenv


# Each member will need their own .env file with this stuff in it 
load_dotenv()

app = Flask(__name__)
app.debug = True

# Each member will need their own .env file with this stuff in it 
def get_connection():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME"),
        port=int(os.getenv("DB_PORT"))
    )

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/student/')
def student():
    connection = get_connection()
    cursor = connection.cursor()
    cursor.execute("SELECT first_name, last_name FROM student")
    students = cursor.fetchall()
    mylist = []

    for student in students:
        mylist.append(student[0] + " " + student[1])

    cursor.close()
    connection.close()
    return render_template('list.html', list = mylist)

#Sending data through parameters in the URL 
#the <name> is the variable sent in the URL
#URL will look like this '127.0.0.1:5000/admin/<nameyouwant>'
@app.route('/admin/<name>')
def admin(name):
    return render_template('admin.html', data = name)

#Sending data through parameters in the URL 
#this time with actual parameter names
#the <username> is the variable sent in the URL
#URL will look like this '127.0.0.1:5000/login/?username=<user>'
@app.route('/profile/', methods = ['Get'])
def profile():
    user = request.args.get('username')
    return render_template('admin.html', data = user)

#Getting parameters throught POST method
#this parameters usually come from a form with a submit button in it
@app.route('/user/', methods = ['Post','Get'])
def user():
    if request.method == 'POST':
        user = request.form['fusername']
        password = request.form['fpassword']
        return render_template('admin.html', data = user)
    if request.method == 'GET':
        return render_template('login.html')

@app.route('/login/')
def login():
    return render_template('login.html')

if __name__ == '__main__':  
    app.run(port=5000)

#to run with refresh as files are updated, use the --debug flag
#> flask --debug run