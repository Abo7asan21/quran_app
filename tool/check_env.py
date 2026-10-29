import sys, os
print("Executable:", sys.executable)
print("sys.path:", sys.path)
paths = [
    r"C:\Users\Abo7asoon\AppData\Local\Programs\Python\Python311\Lib\site-packages",
    r"C:\Users\Abo7asoon\AppData\Local\Programs\Python\Python312\Lib\site-packages",
    r"C:\Users\Abo7asoon\AppData\Roaming\Python\Python311\site-packages",
    r"C:\Users\Abo7asoon\AppData\Roaming\Python\Python312\site-packages",
    r"C:\Users\Abo7asoon\develop\flutter\bin\Lib\site-packages",
    r"C:\Program Files\Python311\Lib\site-packages",
    r"C:\Program Files\Python312\Lib\site-packages",
]
for p in paths:
    print(p, "exists?", os.path.exists(p))
