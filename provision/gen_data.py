import csv
import random
random.seed(12)
first_names=["lena","mary","jerry","dona","jeni","schon","kenna","liya","christy","sandra","miya","shiji","noby","jordan","lal","deepu","sanju","anju","lavanya","diya"]
last_names=["renil","vishnu","akash","thej","kiran","arjun","arun","nelson","shyam","binoj","binu","roy","joseph","jose","tomy","thomas","vinayak","sam","shiv","raj"]
with open("doctors.csv","w",newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["doctor_id","first_name","last_name"])
    for number in range(1,13):
     doctor_id = f"D{number:03}"
     first_name=random.choice(first_names)
     last_name=random.choice(last_names)
     writer.writerow([doctor_id,first_name,last_name])