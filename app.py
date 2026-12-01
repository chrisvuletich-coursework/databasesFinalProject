from flask import Flask, render_template, request
import mysql.connector
import os
from dotenv import load_dotenv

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

@app.route('/login/')
def login():
    return render_template('login.html')

@app.route('/admin/')
def admin():
    return render_template('admin.html')

@app.route('/instructor/')
def instructor():
    return render_template('instructor.html')

@app.route('/student/')
def student():
    return render_template('student.html')



@app.route('/user/', methods = ['Post','Get'])
def user():
    if request.method == 'POST':
        return "No login is implemented yet", 501

    if request.method == 'GET':
        return render_template('login.html')

if __name__ == '__main__':  
    app.run(port=5000)
