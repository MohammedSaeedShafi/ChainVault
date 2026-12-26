import csv
print("FLUSHDB")
with open("sessions.csv",newline="") as file:
    for row in csv.DictReader(file):
        print(f"HSET session:{row['session_id']} doctor_id {row['doctor_id']} login_time {row['login_time']}")
with open("waiting_room.csv",newline="") as file:
    for row in csv.DictReader(file):
        print(f"RPUSH waiting:{row['doctor_id']} {row['patient_id']},{row['arrival_time']}")