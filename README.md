# 🐾 Veterinary Management System

A full-stack Veterinary Management System developed using **Python Flask, MySQL, HTML and CSS**. This application helps manage veterinary clinic operations, including pet owners, pets, veterinarians and appointments through a web-based interface.

## 📌 Project Overview

The Veterinary Management System is designed to simplify the management of veterinary clinic records and daily operations.

It integrates a Flask backend with a MySQL relational database and provides a user-friendly frontend for managing clinic information.

## ✨ Features

- **Dashboard:** Centralized interface for accessing application information.
- **Owner Management:** Manage pet owner records.
- **Pet Management:** Maintain pet information and associated owner details.
- **Veterinarian Management:** Store and manage veterinarian records.
- **Appointment Management:** Schedule and manage veterinary appointments.
- **Appointment Status:** Update appointments as Scheduled, Completed or Cancelled.
- **Database Integration:** Perform database operations using Python and MySQL.
- **Advanced SQL Queries:** Includes SQL queries for retrieving and analyzing related records.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Python | Backend programming |
| Flask | Web framework |
| MySQL | Relational database |
| HTML | Frontend structure |
| CSS | Frontend styling |
| SQL | Database queries and operations |
| Git & GitHub | Version control |

## 🗄️ Database Structure

The database consists of four primary tables:

| Table | Description |
|---|---|
| OWNER | Stores pet owner information |
| PET | Stores pet information |
| VETERINARIAN | Stores veterinarian information |
| APPOINTMENT | Stores appointment details |

### Database Relationships

- An owner can be associated with multiple pets.
- Pets are associated with their respective owners.
- Appointments connect pets with veterinarians.
- Each appointment maintains its date, reason and status.

### SQL Concepts Implemented

- Primary Keys and Foreign Keys
- Table Relationships
- JOIN Operations
- Aggregate Functions
- SQL Views
- Advanced SQL Queries

### Database Views

The project includes the following SQL views:

1. `Pet_Owner_View`
2. `Appointment_Details`
3. `Pet_Appointment_Summary`

## 📂 Project Structure

```text
Veterinary_Management_System/
│
├── app.py
├── database.sql
├── advanced_queries.sql
├── requirements.txt
├── .env.example
├── README.md
│
├── static/
│   └── style.css
│
└── templates/
    ├── base.html
    ├── dashboard.html
    ├── owners.html
    ├── pets.html
    ├── veterinarians.html
    └── appointments.html
```

## ⚙️ Installation and Setup

Follow these steps to run the project locally.

### 1. Clone the Repository

```bash
git clone https://github.com/Hemang-Sharma-19/Veterinary_Management_System.git
```

### 2. Navigate to the Project Directory

```bash
cd Veterinary_Management_System
```

### 3. Create a Virtual Environment

```bash
python -m venv .venv
```

Activate it on Windows:

```bash
.venv\Scripts\activate
```

### 4. Install Dependencies

```bash
pip install -r requirements.txt
```

### 5. Configure MySQL Database

- Open MySQL Workbench.
- Create a database named `veterinary_management` (if it does not already exist).
- Import and execute `database.sql`.
- Execute `advanced_queries.sql` if you want to explore the additional queries.

### 6. Configure Environment Variables

Create a `.env` file in the project root using `.env.example` as a template.

Add your local MySQL configuration:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=veterinary_management
FLASK_SECRET_KEY=your_local_secret_key
```

**Note:** Never upload your actual `.env` file or database credentials to GitHub.

### 7. Run the Flask Application

```bash
python app.py
```

Open your browser and visit:

```text
http://127.0.0.1:5000
```

## 📚 Learning Outcomes

This project provided practical experience in:

- Developing a web application using Python Flask.
- Connecting a Python backend with a MySQL database.
- Designing relational database tables.
- Implementing SQL joins and database views.
- Building frontend interfaces using HTML and CSS.
- Managing application configuration through environment variables.
- Using Git and GitHub for source code management.

## 🚀 Future Improvements

- User authentication and role-based access control.
- Improved dashboard analytics.
- Online deployment.
- Enhanced UI and responsive design.
- Additional reporting and appointment analytics.

## 👨‍💻 Author

**Hemang Sharma**

Computer Science Engineering Student

GitHub: [Hemang-Sharma-19](https://github.com/Hemang-Sharma-19)

---

⭐ If you find this project useful, consider giving the repository a star!

**Repository:** [Veterinary Management System](https://github.com/Hemang-Sharma-19/Veterinary_Management_System)
