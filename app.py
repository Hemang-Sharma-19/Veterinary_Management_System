import os
from datetime import date
from flask import Flask, render_template, request, redirect, url_for, flash
import mysql.connector
from mysql.connector import Error
from dotenv import load_dotenv

load_dotenv()
app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", "change-this-for-local-demo")

def get_db_connection():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "3306")),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "veterinary_management"),
    )

def query_all(sql, params=()):
    conn = get_db_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params)
        return cur.fetchall()
    finally:
        cur.close()
        conn.close()

def execute(sql, params=()):
    conn = get_db_connection()
    try:
        cur = conn.cursor()
        cur.execute(sql, params)
        conn.commit()
        return cur.lastrowid
    finally:
        cur.close()
        conn.close()

@app.route("/")
def dashboard():
    counts = {}
    for table, key in [
        ("OWNER", "owners"), ("PET", "pets"),
        ("VETERINARIAN", "vets"), ("APPOINTMENT", "appointments")
    ]:
        result = query_all(f"SELECT COUNT(*) AS total FROM {table}")
        counts[key] = result[0]["total"]
    upcoming = query_all("""
        SELECT a.Appointment_id, a.Appointment_date, a.Reason,
               p.Name AS Pet_name, o.Name AS Owner_name, v.Name AS Vet_name, a.Status
        FROM APPOINTMENT a
        JOIN PET p ON a.Pet_id = p.Pet_id
        JOIN OWNER o ON p.Owner_id = o.Owner_id
        JOIN VETERINARIAN v ON a.Vet_id = v.Vet_id
        ORDER BY a.Appointment_date DESC, a.Appointment_id DESC LIMIT 5
    """)
    return render_template("dashboard.html", counts=counts, appointments=upcoming)

@app.route("/owners", methods=["GET", "POST"])
def owners():
    if request.method == "POST":
        name = request.form.get("name", "").strip()
        phone = request.form.get("phone", "").strip()
        email = request.form.get("email", "").strip() or None
        address = request.form.get("address", "").strip() or None
        if not name or not phone:
            flash("Owner name and phone are required.", "error")
        else:
            try:
                execute("INSERT INTO OWNER (Name, Phone, Email, Address) VALUES (%s,%s,%s,%s)",
                        (name, phone, email, address))
                flash("Owner added successfully.", "success")
                return redirect(url_for("owners"))
            except Error as e:
                flash(f"Database error: {e}", "error")
    return render_template("owners.html", owners=query_all("SELECT * FROM OWNER ORDER BY Owner_id DESC"))

@app.route("/owners/delete/<int:owner_id>", methods=["POST"])
def delete_owner(owner_id):
    try:
        execute("DELETE FROM OWNER WHERE Owner_id=%s", (owner_id,))
        flash("Owner deleted. (Owners with pets cannot be deleted due to the foreign-key rule.)", "success")
    except Error:
        flash("Cannot delete this owner while pets are linked to them. Delete or reassign the pets first.", "error")
    return redirect(url_for("owners"))

@app.route("/pets", methods=["GET", "POST"])
def pets():
    if request.method == "POST":
        name = request.form.get("name", "").strip()
        species = request.form.get("species", "").strip()
        breed = request.form.get("breed", "").strip() or None
        owner_id = request.form.get("owner_id", type=int)
        if not name or not species or not owner_id:
            flash("Pet name, species, and owner are required.", "error")
        else:
            try:
                execute("INSERT INTO PET (Name, Species, Breed, Owner_id) VALUES (%s,%s,%s,%s)",
                        (name, species, breed, owner_id))
                flash("Pet added successfully.", "success")
                return redirect(url_for("pets"))
            except Error as e:
                flash(f"Database error: {e}", "error")
    return render_template("pets.html",
        pets=query_all("""SELECT p.*, o.Name AS Owner_name FROM PET p JOIN OWNER o ON p.Owner_id=o.Owner_id ORDER BY p.Pet_id DESC"""),
        owners=query_all("SELECT Owner_id, Name FROM OWNER ORDER BY Name"))

@app.route("/pets/delete/<int:pet_id>", methods=["POST"])
def delete_pet(pet_id):
    try:
        execute("DELETE FROM PET WHERE Pet_id=%s", (pet_id,))
        flash("Pet deleted successfully.", "success")
    except Error:
        flash("Cannot delete this pet while appointments are linked to it. Delete its appointments first.", "error")
    return redirect(url_for("pets"))

@app.route("/veterinarians", methods=["GET", "POST"])
def veterinarians():
    if request.method == "POST":
        name = request.form.get("name", "").strip()
        specialization = request.form.get("specialization", "").strip()
        phone = request.form.get("phone", "").strip() or None
        if not name or not specialization:
            flash("Veterinarian name and specialization are required.", "error")
        else:
            try:
                execute("INSERT INTO VETERINARIAN (Name, Specialization, Phone) VALUES (%s,%s,%s)",
                        (name, specialization, phone))
                flash("Veterinarian added successfully.", "success")
                return redirect(url_for("veterinarians"))
            except Error as e:
                flash(f"Database error: {e}", "error")
    return render_template("veterinarians.html", vets=query_all("SELECT * FROM VETERINARIAN ORDER BY Vet_id DESC"))

@app.route("/veterinarians/delete/<int:vet_id>", methods=["POST"])
def delete_vet(vet_id):
    try:
        execute("DELETE FROM VETERINARIAN WHERE Vet_id=%s", (vet_id,))
        flash("Veterinarian deleted successfully.", "success")
    except Error:
        flash("Cannot delete this veterinarian while appointments are linked to them.", "error")
    return redirect(url_for("veterinarians"))

@app.route("/appointments", methods=["GET", "POST"])
def appointments():
    if request.method == "POST":
        pet_id = request.form.get("pet_id", type=int)
        vet_id = request.form.get("vet_id", type=int)
        appointment_date = request.form.get("appointment_date", "")
        reason = request.form.get("reason", "").strip()
        status = request.form.get("status", "Scheduled")
        if not all([pet_id, vet_id, appointment_date, reason]):
            flash("Pet, veterinarian, date, and reason are required.", "error")
        else:
            try:
                execute("""INSERT INTO APPOINTMENT (Appointment_date, Reason, Pet_id, Vet_id, Status)
                           VALUES (%s,%s,%s,%s,%s)""",
                        (appointment_date, reason, pet_id, vet_id, status))
                flash("Appointment booked successfully.", "success")
                return redirect(url_for("appointments"))
            except Error as e:
                flash(f"Database error: {e}", "error")
    appts = query_all("""
        SELECT a.*, p.Name AS Pet_name, o.Name AS Owner_name, v.Name AS Vet_name
        FROM APPOINTMENT a
        JOIN PET p ON a.Pet_id=p.Pet_id
        JOIN OWNER o ON p.Owner_id=o.Owner_id
        JOIN VETERINARIAN v ON a.Vet_id=v.Vet_id
        ORDER BY a.Appointment_date DESC, a.Appointment_id DESC
    """)
    return render_template("appointments.html", appointments=appts,
        pets=query_all("SELECT Pet_id, Name FROM PET ORDER BY Name"),
        vets=query_all("SELECT Vet_id, Name FROM VETERINARIAN ORDER BY Name"),
        today=date.today().isoformat())

@app.route("/appointments/status/<int:appointment_id>", methods=["POST"])
def update_appointment_status(appointment_id):
    status = request.form.get("status")
    if status not in ("Scheduled", "Completed", "Cancelled"):
        flash("Invalid appointment status.", "error")
    else:
        execute("UPDATE APPOINTMENT SET Status=%s WHERE Appointment_id=%s", (status, appointment_id))
        flash("Appointment status updated.", "success")
    return redirect(url_for("appointments"))

@app.route("/appointments/delete/<int:appointment_id>", methods=["POST"])
def delete_appointment(appointment_id):
    execute("DELETE FROM APPOINTMENT WHERE Appointment_id=%s", (appointment_id,))
    flash("Appointment deleted.", "success")
    return redirect(url_for("appointments"))

if __name__ == "__main__":
    app.run(debug=True)
