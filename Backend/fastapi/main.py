from fastapi import FastAPI, HTTPException, Body, Depends
from fastapi.security import OAuth2PasswordBearer
from pydantic import BaseModel
import psycopg2
import os
from psycopg2.extras import RealDictCursor
from passlib.context import CryptContext
import jwt
import datetime
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins (replace with your Flutter app's URL in production)
    allow_credentials=True,
    allow_methods=["*"],  # Allow all methods
    allow_headers=["*"],  # Allow all headers
)

# Load database credentials from environment variables
DB_NAME = os.getenv("DB_NAME", "postgres")
DB_USER = os.getenv("DB_USER", "flutter_admin")
DB_PASSWORD = os.getenv("DB_PASSWORD", "Nazar@786")  # Change this in environment
DB_HOST = os.getenv("DB_HOST", "flutter-auth-db.postgres.database.azure.com")
DB_PORT = os.getenv("DB_PORT", "5432")

SECRET_KEY = os.getenv("SECRET_KEY", "your-common-secret-key")
ALGORITHM = "HS256"

# Password hashing
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Database Connection Function
def get_db_connection():
    try:
        return psycopg2.connect(
            dbname=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD,
            host=DB_HOST,
            port=DB_PORT,
            cursor_factory=RealDictCursor
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Database connection failed: {str(e)}")

# Request Models
class LoginRequest(BaseModel):
    username: str
    password: str

class SignupRequest(BaseModel):
    name: str
    username: str
    email: str
    password: str

# JWT Token Generation
def create_jwt_token(data: dict):
    expiration = datetime.datetime.utcnow() + datetime.timedelta(days=1)
    data.update({"exp": expiration})
    return jwt.encode(data, SECRET_KEY, algorithm=ALGORITHM)

# OAuth2 scheme for token authentication
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="students/login")

# **STUDENT SIGNUP**
@app.post("/students/signup")
def student_signup(request: SignupRequest):
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                # Check if username or email already exists
                cursor.execute("SELECT * FROM students WHERE username = %s OR email = %s",
                               (request.username, request.email))
                existing_user = cursor.fetchone()

                if existing_user:
                    raise HTTPException(status_code=400, detail="Username or email already exists")

                # Store password directly (plain text)
                cursor.execute("INSERT INTO students (name, username, email, password) VALUES (%s, %s, %s, %s)",
                               (request.name, request.username, request.email, request.password))  # No hashing
                conn.commit()
        return {"message": "Student signup successful"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# **CARETAKER SIGNUP**
@app.post("/caretaker/signup")
def caretaker_signup(request: SignupRequest):
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                # Check if username or email already exists
                cursor.execute("SELECT * FROM caretaker WHERE username = %s OR email = %s",
                               (request.username, request.email))
                existing_user = cursor.fetchone()

                if existing_user:
                    raise HTTPException(status_code=400, detail="Username or email already exists")

                # Store password directly (plain text)
                cursor.execute("INSERT INTO caretaker (name, username, email, password) VALUES (%s, %s, %s, %s)",
                               (request.name, request.username, request.email, request.password))  # No hashing
                conn.commit()
        return {"message": "Caretaker signup successful"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# **STUDENT LOGIN**
@app.post("/students/login")
def student_login(request: LoginRequest):
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT * FROM students WHERE username = %s OR email = %s",
                               (request.username, request.username))  # Check both username & email
                user = cursor.fetchone()

                if not user or request.password != user["password"]:  # Direct comparison
                    raise HTTPException(status_code=401, detail="Invalid credentials")

                token = create_jwt_token({"sub": user["username"]})
                return {"message": "Student login successful", "token": token}
    except Exception as e:
        return {"error": str(e)}

# **CARETAKER LOGIN**
@app.post("/caretaker/login")
def caretaker_login(request: LoginRequest):
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT * FROM caretaker WHERE username = %s OR email = %s",
                               (request.username, request.username))  # Check both username & email
                user = cursor.fetchone()

                if not user or request.password != user["password"]:  # Direct comparison
                    raise HTTPException(status_code=401, detail="Invalid credentials")

                token = create_jwt_token({"sub": user["username"]})
                return {"message": "Caretaker login successful", "token": token}
    except Exception as e:
        return {"error": str(e)}

# **Get Current Student**
@app.get("/students/me")
def get_current_student(token: str = Depends(oauth2_scheme)):
    try:
        # Remove "Bearer " prefix if present
        if token.startswith("Bearer "):
            token = token.split(" ")[1]

        # Decode the JWT token
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        username = payload.get("sub")

        if not username:
            raise HTTPException(status_code=401, detail="Invalid token: Missing 'sub' claim")

        # Fetch user details from the students table
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT name, username, email FROM students WHERE username = %s", (username,))
                student = cursor.fetchone()

                if not student:
                    raise HTTPException(status_code=404, detail="Student not found")

        # Return only the required fields
        return {
            "name": student["name"],
            "username": student["username"],
            "email": student["email"],
        }

    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Expired token")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/students")
def get_all_students():
    try:
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT username FROM students")
                students = cursor.fetchall()

                if not students:
                    raise HTTPException(status_code=404, detail="No students found")

                return [student["username"] for student in students]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
@app.put("/students/me")
def update_student_profile(
    name: str = Body(...),
    email: str = Body(...),
    username: str = Body(...),
    token: str = Depends(oauth2_scheme)
):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        current_username = payload.get("sub")

        # Check if username is being changed
        if username != current_username:
            with get_db_connection() as conn:
                with conn.cursor() as cursor:
                    cursor.execute(
                        "SELECT * FROM students WHERE username = %s AND username != %s",
                        (username, current_username)
                    )
                    existing_user = cursor.fetchone()
                    if existing_user:
                        raise HTTPException(status_code=400, detail="Username already exists")

        # Proceed with update
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(
                    "UPDATE students SET name = %s, email = %s, username = %s WHERE username = %s",
                    (name, email, username, current_username)
                )
                conn.commit()

        # Return new token if username changed
        if username != current_username:
            new_token = create_jwt_token({"sub": username})
            return {"message": "Profile updated successfully", "new_token": new_token}
        else:
            return {"message": "Profile updated successfully"}

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
@app.get("/caretaker/me")
def get_current_caretaker(token: str = Depends(oauth2_scheme)):
    try:
        # Remove "Bearer " prefix if present
        if token.startswith("Bearer "):
            token = token.split(" ")[1]

        # Decode the JWT token
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        username = payload.get("sub")

        if not username:
            raise HTTPException(status_code=401, detail="Invalid token: Missing 'sub' claim")

        # Fetch user details from the caretaker table
        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT name, username, email FROM caretaker WHERE username = %s", (username,))
                caretaker = cursor.fetchone()

                if not caretaker:
                    raise HTTPException(status_code=404, detail="Caretaker not found")

        # Return only the required fields
        return {
            "name": caretaker["name"],
            "username": caretaker["username"],
            "email": caretaker["email"],
        }

    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Expired token")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
@app.put("/caretaker/me")
def update_caretaker_profile(
    name: str = Body(...),
    username: str = Body(...),
    email: str = Body(...),
    token: str = Depends(oauth2_scheme)
):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        current_username = payload.get("sub")  # Get the current username from the token

        print(f"🔑 Current Username: {current_username}")
        print(f"🔄 New Username: {username}")
        print(f"📝 New Name: {name}")
        print(f"📧 New Email: {email}")

        with get_db_connection() as conn:
            with conn.cursor() as cursor:
                # Check if the new username already exists (excluding the current user)
                if username != current_username:
                    cursor.execute(
                        "SELECT * FROM caretaker WHERE username = %s AND username != %s",
                        (username, current_username)
                    )
                    existing_user = cursor.fetchone()

                    if existing_user:
                        raise HTTPException(status_code=400, detail="Username already exists")

                # Update the caretaker's profile in the database
                cursor.execute(
                    "UPDATE caretaker SET name = %s, username = %s, email = %s WHERE username = %s",
                    (name, username, email, current_username)
                )
                conn.commit()

                print("✅ Database updated successfully")

        # If username changed, return a new token
        if username != current_username:
            new_token = create_jwt_token({"sub": username})
            return {"message": "Profile updated successfully", "new_token": new_token}
        else:
            return {"message": "Profile updated successfully"}
    except Exception as e:
        print(f"⚠️ Error updating caretaker profile: {e}")
        raise HTTPException(status_code=500, detail=str(e))
# Test Route
@app.get("/")
def home():
    return {"message": "Welcome to the backend API!"}