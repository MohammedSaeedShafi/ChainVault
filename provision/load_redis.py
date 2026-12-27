#FLUSHDB actually deletes the data so that it does not get mixed with old data 
#flag is the text that students must find out .Flags must be added after the script only otherwise the flag will get deleted
import csv
print("FLUSHDB")
#this saves one note for each login and also save the doctor and login time
with open("sessions.csv",newline="") as file:
    for row in csv.DictReader(file):
        print(f"HSET session:{row['session_id']} doctor_id {row['doctor_id']} login_time {row['login_time']}")
#it creates waiting list for each doctor and each patient is added to the end of the list with their arrival time
with open("waiting_room.csv",newline="") as file:
    for row in csv.DictReader(file):
        print(f"RPUSH waiting:{row['doctor_id']} {row['patient_id']},{row['arrival_time']}")