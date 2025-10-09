from flask import Flask, request, jsonify
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity

from werkzeug.security import generate_password_hash, check_password_hash
from flask_cors import CORS
from pymongo import MongoClient

app = Flask(__name__)
CORS(app)
app.config['JWT_SECRET_KEY'] = 'super-secret-key'  # change in production
jwt = JWTManager(app)

# Connect to MongoDB
client = MongoClient("mongodb://localhost:27017/")  # default MongoDB port
db = client["flask_auth_db"]  # database
users_collection = db["users"]  # collection


@app.route('/signup', methods=['POST'])
def signup():
    data = request.get_json()
    email = data.get('email')
    password = data.get('password')
    full_name = data.get('full_name')

    if not email or not password or not full_name:
        return jsonify({"msg": "Full name, email, and password are required"}), 400

    if users_collection.find_one({"email": email}):
        return jsonify({"msg": "User already exists"}), 400

    # Hash password
    password_hash = generate_password_hash(password)

    # Store user
    users_collection.insert_one({
        "email": email,
        "full_name": full_name,
        "password_hash": password_hash,
        "phone": data.get("phone"),
        "alternate_email": data.get("alternate_email"),
        "student_id": data.get("student_id"),
        "department": data.get("department"),
        "organization": data.get("organization"),
        "address": data.get("address"),
        "profile_image": data.get("profile_image")
    })

    # Automatically login after signup
    access_token = create_access_token(identity=email)

    return jsonify({"msg": "Signup successful", "token": access_token}), 201


@app.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    email = data.get('email')
    password = data.get('password')

    if not email or not password:
        return jsonify({"msg": "Email and password required"}), 400

    user = users_collection.find_one({"email": email})
    if not user or not check_password_hash(user['password_hash'], password):
        return jsonify({"msg": "Invalid credentials"}), 401

    # Create JWT token
    access_token = create_access_token(identity=email)
    return jsonify({"token": access_token}), 200

@app.route('/dashboard', methods=['GET'])
@jwt_required()   # require valid JWT from login
def dashboard():
    current_user_email = get_jwt_identity()
    user = users_collection.find_one({"email": current_user_email}, {"_id": 0, "password_hash": 0})

    if not user:
        return jsonify({"msg": "User not found"}), 404

    # Dummy placeholders (replace with DB queries later)
    lost_items = [
        {"id": "1", "title": "Bag near Library", "description": "Black backpack", "time": "2 hrs ago"},
        {"id": "2", "title": "Wallet", "description": "Brown leather wallet", "time": "Yesterday"},
    ]
    notifications = [
        {"id": "1", "type": "scan", "message": "Someone scanned your QR", "time": "5 min ago"},
    ]

    return jsonify({
        "user": user,
        "lostItems": lost_items,
        "notifications": notifications
    }), 200
if __name__ == '__main__':
    app.run(debug=True)

