import csv
import random
#this will help to make the random choices same every time so that everyone gets the same data
random.seed(12)
#this is the list of words is used for creating names and medicines
first_names=["lena","mary","jerry","dona","jeni","schon","kenna","liya","christy","sandra","miya","shiji","noby","jordan","lal","deepu","sanju","anju","lavanya","diya"]
last_names=["renil","vishnu","akash","thej","kiran","arjun","arun","nelson","shyam","binoj","binu","roy","joseph","jose","tomy","thomas","vinayak","sam","shiv","raj"]
purposes=["headache","fever","backpain","dental_issues","vomiting","cough","throat_pain","stomach_pain"]
notes=["take rest for 1 week","take prescribed medicine","avoid trips","see specialist doctor","come after 3 days","need further examination","take lab test","becoming better"]
medicines=["paracetamol","ibuprofen","aspirin","amoxicillin","cetirizine","omeprazole","metformin","loratadine"]
doses=["once a week","twice a day","morning only","at night"]
#this creates 12 doctors from D001 to D012 and the names are randomly taken
with open("doctors.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["doctor_id","first_name","last_name"])
    for number in range(1,13):
     doctor_id = f"D{number:03}"
     first_name=random.choice(first_names)
     last_name=random.choice(last_names)
     writer.writerow([doctor_id,first_name,last_name])

with open("patients.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["patient_id","first_name","last_name","birthdate"])
    for number in range(1,501):
      patient_id = f"P{number:03}"
      first_name=random.choice(first_names)
      last_name=random.choice(last_names)
      year = random.randint(1965,2015)
      month = random.randint(1,12)
      day = random.randint(1,28)
      birthdate = f"{year}-{month:02}-{day:02}"
      writer.writerow([patient_id,first_name,last_name,birthdate])

#this creates 2000 appointments and takes patients from P001 to P500 and doctors from D001 to D012
with open("appointments.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["appointment_id","patient_id","doctor_id","date","purpose"])
    for number in range(1,2001):
      appointment_id = f"A{number:04}"
      patient_id = f"P{random.randint(1,500):03}"
      doctor_id = f"D{random.randint(1,12):03}"
      purpose =random.choice(purposes)
      year = random.randint(2025,2026)
      month = random.randint(1,12)
      day = random.randint(1,28)
      result_date = f"{year}-{month:02}-{day:02}"
      writer.writerow([appointment_id,patient_id,doctor_id,result_date,purpose])

with open("notes.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["note_id","patient_id","doctor_id","date","note"])
    for number in range(1,801):
      note_id = f"N{number:03}"
      patient_id = f"P{random.randint(1,500):03}"
      doctor_id = f"D{random.randint(1,12):03}"
      note =random.choice(notes)
      year = random.randint(2025,2026)
      month = random.randint(1,12)
      day = random.randint(1,28)
      result_date = f"{year}-{month:02}-{day:02}"
      writer.writerow([note_id,patient_id,doctor_id,result_date,note])

with open("prescriptions.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["prescription_id","patient_id","doctor_id","date","medicine","dose"])
    for number in range(1,401):
      prescription_id = f"R{number:03}"
      patient_id= f"P{random.randint(1,500):03}"
      doctor_id = f"D{random.randint(1,12):03}"
      medicine =random.choice(medicines)
      dose =random.choice(doses)
      year = random.randint(2025,2026)
      month = random.randint(1,12)
      day = random.randint(1,28)
      result_date = f"{year}-{month:02}-{day:02}"
      writer.writerow([prescription_id,patient_id,doctor_id,result_date,medicine,dose])

#this creates one morning login for each doctor and it puts 30 patients in the waiting room
with open("sessions.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["session_id","doctor_id","login_time"])
    for number in range(1,13):
     doctor_id = f"D{number:03}"
     session_id=f"S{random.randint(100000,999999)}"
     hour=random.randint(7,9)
     minute=random.randint(0,59)
     login_time=f"{hour:02}:{minute:02}"
     writer.writerow([session_id,doctor_id,login_time])

with open("waiting_room.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["waiting_id","patient_id","doctor_id","arrival_time"])
    for number in range(1,31):
     doctor_id = f"D{random.randint(1,12):03}"
     waiting_id=f"W{number:03}"
     patient_id= f"P{random.randint(1,500):03}"
     hour=random.randint(8,11)
     minute=random.randint(0,59)
     arrival_time=f"{hour:02}:{minute:02}"
     writer.writerow([waiting_id,patient_id,doctor_id,arrival_time])
