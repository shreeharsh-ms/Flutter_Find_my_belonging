import eventlet
eventlet.monkey_patch()

from flask import Flask, request, jsonify
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
from flask_cors import CORS
from pymongo import MongoClient
from flask_socketio import SocketIO, emit, join_room
import qrcode
import base64
from io import BytesIO
import uuid
from datetime import datetime
from bson import ObjectId

app = Flask(__name__)
CORS(app)
app.config['JWT_SECRET_KEY'] = 'super-secret-key'  # Change in production
jwt = JWTManager(app)
socketio = SocketIO(
    app,
    cors_allowed_origins="*",
    async_mode="eventlet",  # or "gevent" if you prefer
    transports=["websocket"]  # <--- FORCE pure WebSocket (Flutter Web prefers this)
)


# -------------------------------
# MongoDB Setup
# -------------------------------
client = MongoClient("mongodb://localhost:27017/")  # Default MongoDB port
db = client["flask_auth_db"]  # Database
users_collection = db["users"]
items_collection = db["items"]  # NEW: Items collection
messages_collection = db["messages"]

# Add this collection after your existing MongoDB collections
found_items_collection = db["found_items"]  # Collection for found item reports


# -------------------------------
# Helper function to generate QR code
# -------------------------------
def generate_user_qr(user_custom_id):
    qr_data = f"{user_custom_id}"
    qr_img = qrcode.make(qr_data)
    buffered = BytesIO()
    qr_img.save(buffered, format="PNG")
    qr_base64 = base64.b64encode(buffered.getvalue()).decode('utf-8')
    return qr_base64

# -------------------------------
# User Signup
# -------------------------------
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

    password_hash = generate_password_hash(password)
    custom_id = f"FMB_USER_{uuid.uuid4().hex[:8]}"  # Unique human-readable ID

    user_doc = {
        "email": email,
        "full_name": full_name,
        "password_hash": password_hash,
        "phone": data.get("phone"),
        "alternate_email": data.get("alternate_email"),
        "student_id": data.get("student_id"),
        "department": data.get("department"),
        "organization": data.get("organization"),
        "address": data.get("address"),
        "profile_image": data.get("profile_image"),
        "custom_id": custom_id
    }

    inserted = users_collection.insert_one(user_doc)
    qr_base64 = generate_user_qr(custom_id)

    users_collection.update_one(
        {"_id": inserted.inserted_id},
        {"$set": {"qr_code": qr_base64}}
    )

    access_token = create_access_token(identity=email)
    return jsonify({
        "msg": "Signup successful",
        "token": access_token,
        "qr_code": qr_base64,
        "custom_id": custom_id
    }), 201

# -------------------------------
# User Login
# -------------------------------
@app.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    print("Received login data:", data)  # <-- Print all received data

    email = data.get('email')
    password = data.get('password')

    if not email or not password:
        return jsonify({"msg": "Email and password required"}), 400

    # Find user in MongoDB
    user = users_collection.find_one({"email": email})
    if not user:
        return jsonify({"msg": "Invalid credentials"}), 401

    if not check_password_hash(user['password_hash'], password):
        return jsonify({"msg": "Invalid credentials"}), 401

    # Create JWT access token
    access_token = create_access_token(identity=email)

    # Extract fields from DB
    qr_base64 = user.get('qr_code', None)
    user_id = user.get('custom_id', None)
    full_name = user.get('full_name', email.split('@')[0])
    department = user.get('department')
    if not department:  # None or empty string
        department = 'General'

    # Print user info for debugging
    print("User found:", {
        "userId": user_id,
        "full_name": full_name,
        "department": department,
        "qr_code": qr_base64
    })

    # Return all relevant info
    return jsonify({
        "token": access_token,
        "qr_code": qr_base64,
        "userId": user_id,
        "full_name": full_name,
        "department": department  # <-- Added department
    }), 200

# -------------------------------
# Dashboard
# -------------------------------
@app.route('/dashboard', methods=['GET'])
@jwt_required()
def dashboard():
    current_user_email = get_jwt_identity()
    user = users_collection.find_one({"email": current_user_email}, {"_id": 0, "password_hash": 0})

    if not user:
        return jsonify({"msg": "User not found"}), 404

    # Dummy placeholders for now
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

# -------------------------------
# Get Item by custom_id
# -------------------------------
@app.route('/get_item', methods=['GET'])
def get_item():
    custom_id = request.args.get('custom_id')
    if not custom_id:
        return jsonify({"msg": "custom_id is required"}), 400

    # Normalize the ID to include prefix if missing
    if not custom_id.startswith("FMB_USER_"):
        custom_id = f"FMB_USER_{custom_id}"

    user = users_collection.find_one({"custom_id": custom_id}, {"_id": 0})
    if not user:
        return jsonify({"msg": "User/item not found"}), 404

    user_info = {
        "ownerName": user.get("full_name", "Unknown"),
        "ownerEmail": user.get("email", "Unknown"),
        "department": user.get("department", "Unknown"),
        "userId": user.get("custom_id"),
        "ownerPhoto": user.get("ownerPhoto")
    }

    return jsonify(user_info), 200

@app.route('/messages/send', methods=['POST'])
@jwt_required()
def send_message():
    data = request.get_json()
    
    # Get sender info
    sender_email = get_jwt_identity()
    sender = users_collection.find_one({"email": sender_email})
    if not sender:
        return jsonify({"msg": "Sender not found"}), 404

    # Extract fields
    receiver_id = data.get("receiver_id")
    message_text = data.get("message")
    chat_id = data.get("chat_id")

    # Validate inputs
    if not receiver_id:
        return jsonify({"msg": "receiver_id is required"}), 400
    if not receiver_id.startswith("FMB_USER_"):
        return jsonify({"msg": "Invalid receiver_id format"}), 400
    if not message_text:
        return jsonify({"msg": "message is required"}), 400

    # Generate consistent chat_id if not provided
    if not chat_id:
        ids = sorted([sender['custom_id'], receiver_id])
        chat_id = f"CHAT_{ids[0]}_{ids[1]}"

    # Prepare message document
    message_doc = {
        "chat_id": chat_id,
        "sender_id": sender["custom_id"],
        "receiver_id": receiver_id,
        "message": message_text,
        "timestamp": datetime.utcnow()
    }

    # Insert into MongoDB
    result = messages_collection.insert_one(message_doc)
    
    # Emit real-time message via WebSocket
    socketio.emit('new_message', {
        'chat_id': chat_id,
        'sender_id': sender["custom_id"],
        'receiver_id': receiver_id,
        'message': message_text,
        'timestamp': datetime.utcnow().isoformat()
    }, room=chat_id)

    return jsonify({
        "msg": "Message sent successfully",
        "chat_id": chat_id,
        "message_id": str(result.inserted_id)
    }), 201

# -------------------------------
# Get messages for a chat
# -------------------------------
@app.route('/messages/<chat_id>', methods=['GET'])
@jwt_required()
def get_messages(chat_id):
    # Get current user to identify sender
    current_user_email = get_jwt_identity()
    current_user = users_collection.find_one({"email": current_user_email})
    if not current_user:
        return jsonify({"msg": "User not found"}), 404

    current_user_id = current_user["custom_id"]

    messages_cursor = messages_collection.find(
        {"chat_id": chat_id},
        {"_id": 0}
    ).sort("timestamp", 1)

    messages = []
    for msg in messages_cursor:
        # Convert timestamp to ISO format
        if "timestamp" in msg:
            ts = msg["timestamp"]
            if isinstance(ts, datetime):
                msg["timestamp"] = ts.isoformat()

        # Add sender identification for frontend
        msg["is_sender"] = msg["sender_id"] == current_user_id
        messages.append(msg)

    return jsonify(messages), 200

# -------------------------------
# Get all chats for logged-in user - FIXED VERSION
# -------------------------------
@app.route('/chats', methods=['GET'])
@jwt_required()
def get_user_chats():
    user_email = get_jwt_identity()
    user = users_collection.find_one({"email": user_email})
    if not user:
        return jsonify({"msg": "User not found"}), 404
        
    user_id = user["custom_id"]

    # Get the latest message from each chat
    pipeline = [
        {
            "$match": {
                "$or": [
                    {"sender_id": user_id},
                    {"receiver_id": user_id}
                ]
            }
        },
        {
            "$sort": {"timestamp": -1}
        },
        {
            "$group": {
                "_id": "$chat_id",
                "last_message": {"$first": "$message"},
                "sender_id": {"$first": "$sender_id"},
                "receiver_id": {"$first": "$receiver_id"},
                "timestamp": {"$first": "$timestamp"},
            }
        },
        {
            "$sort": {"timestamp": -1}
        }
    ]
    
    chats = list(messages_collection.aggregate(pipeline))
    
    # Format the response
    chat_list = []
    for chat in chats:
        # Determine the other user in the chat
        other_user_id = chat["receiver_id"] if chat["sender_id"] == user_id else chat["sender_id"]
        
        # Get other user's details
        other_user = users_collection.find_one(
            {"custom_id": other_user_id}, 
            {"_id": 0, "full_name": 1, "email": 1}
        )
        
        chat_list.append({
            "chat_id": chat["_id"],
            "last_message": chat["last_message"],
            "sender_id": chat["sender_id"],
            "receiver_id": chat["receiver_id"],
            "other_user_name": other_user.get("full_name", "Unknown") if other_user else "Unknown",
            "other_user_email": other_user.get("email", "") if other_user else "",
            "timestamp": chat["timestamp"].isoformat() if isinstance(chat["timestamp"], datetime) else str(chat["timestamp"]),
        })

    return jsonify(chat_list), 200

# -------------------------------
# WebSocket Event Handlers
# -------------------------------
@socketio.on('connect')
def handle_connect():
    print(f"Client connected: {request.sid}")

@socketio.on('disconnect')
def handle_disconnect():
    print(f"Client disconnected: {request.sid}")

@socketio.on('join_chat')
def handle_join_chat(data):
    try:
        chat_id = data.get('chat_id')
        if chat_id:
            join_room(chat_id)
            print(f"User joined chat room: {chat_id}")
            emit('user_joined', {'chat_id': chat_id, 'message': 'User joined chat'}, room=chat_id)
        else:
            print("No chat_id provided for join_chat")
    except Exception as e:
        print(f"Error in join_chat: {e}")

@socketio.on('leave_chat')
def handle_leave_chat(data):
    chat_id = data.get('chat_id')
    # SocketIO automatically handles leaving rooms on disconnect
    print(f"User left chat room: {chat_id}")

@socketio.on('typing')
def handle_typing(data):
    try:
        chat_id = data.get('chat_id')
        user_id = data.get('user_id')
        is_typing = data.get('is_typing', False)
        
        if chat_id and user_id:
            emit('user_typing', {
                'user_id': user_id,
                'is_typing': is_typing
            }, room=chat_id, include_self=False)
            print(f"User {user_id} typing in {chat_id}: {is_typing}")
        else:
            print("Missing chat_id or user_id in typing event")
    except Exception as e:
        print(f"Error in typing handler: {e}")

@socketio.on('message_read')
def handle_message_read(data):
    try:
        chat_id = data.get('chat_id')
        user_id = data.get('user_id')
        message_id = data.get('message_id')
        
        if chat_id and user_id:
            # Update message read status in database (you can implement this)
            emit('message_read_update', {
                'user_id': user_id,
                'message_id': message_id,
                'chat_id': chat_id
            }, room=chat_id)
            print(f"User {user_id} read message in {chat_id}")
    except Exception as e:
        print(f"Error in message_read handler: {e}")

# -------------------------------
# Health check endpoint
# -------------------------------
@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "service": "Flask Auth API"
    }), 200
# Add these imports at the top
# -------------------------------
# Report Found Item
# -------------------------------
@app.route('/found_items/report', methods=['POST'])
@jwt_required()
def report_found_item():
    try:
        current_user_email = get_jwt_identity()
        data = request.get_json()
        
        # Get finder info from database
        finder = users_collection.find_one({"email": current_user_email})
        if not finder:
            return jsonify({"msg": "Finder not found"}), 404

        # Validate required fields
        required_fields = ['item_name', 'item_category', 'item_description', 'found_location', 'owner_info']
        for field in required_fields:
            if field not in data:
                return jsonify({"msg": f"Missing required field: {field}"}), 400

        # Verify owner exists
        owner_id = data['owner_info'].get('owner_id')
        if not owner_id:
            return jsonify({"msg": "Owner ID is required"}), 400

        owner = users_collection.find_one({"custom_id": owner_id})
        if not owner:
            return jsonify({"msg": "Item owner not found"}), 404

        # Create found item document
        found_item_doc = {
            "report_id": f"FOUND_{uuid.uuid4().hex[:8]}",
            "finder_id": finder["custom_id"],
            "finder_email": finder["email"],
            "finder_name": finder.get("full_name", "Unknown"),
            "finder_department": finder.get("department", "Unknown"),
            "finder_phone": finder.get("phone", ""),
            
            "owner_id": owner_id,
            "owner_email": owner.get("email", ""),
            "owner_name": owner.get("full_name", "Unknown"),
            "owner_department": owner.get("department", "Unknown"),
            "owner_phone": owner.get("phone", ""),
            
            "item_name": data['item_name'],
            "item_category": data['item_category'],
            "item_description": data['item_description'],
            "found_location": data['found_location'],
            "found_date_time": datetime.utcnow(),
            
            "evidence_image": data.get('evidence_image'),  # Base64 image
            "status": "reported",  # reported, contacted, returned, closed
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow()
        }

        # Insert into database
        result = found_items_collection.insert_one(found_item_doc)
        
        # Emit real-time notification to item owner via WebSocket
        socketio.emit('new_found_item_report', {
            'report_id': found_item_doc['report_id'],
            'finder_name': found_item_doc['finder_name'],
            'item_name': found_item_doc['item_name'],
            'found_location': found_item_doc['found_location'],
            'timestamp': datetime.utcnow().isoformat()
        }, room=owner_id)  # Send to owner's room

        return jsonify({
            "msg": "Found item report submitted successfully",
            "report_id": found_item_doc['report_id'],
            "status": "reported"
        }), 201

    except Exception as e:
        print(f"Error reporting found item: {e}")
        return jsonify({"msg": "Internal server error", "error": str(e)}), 500

# -------------------------------
# Get My Found Item Reports (as finder)
# -------------------------------
@app.route('/found_items/my_reports', methods=['GET'])
@jwt_required()
def get_my_found_reports():
    try:
        current_user_email = get_jwt_identity()
        user = users_collection.find_one({"email": current_user_email})
        if not user:
            return jsonify({"msg": "User not found"}), 404

        user_id = user["custom_id"]
        
        # Get reports where current user is the finder
        reports = list(found_items_collection.find(
            {"finder_id": user_id},
            {"_id": 0, "evidence_image": 0}  # Exclude binary data and MongoDB _id
        ).sort("created_at", -1))

        # Convert datetime objects to strings
        for report in reports:
            for key, value in report.items():
                if isinstance(value, datetime):
                    report[key] = value.isoformat()

        return jsonify({"reports": reports}), 200

    except Exception as e:
        print(f"Error fetching found reports: {e}")
        return jsonify({"msg": "Internal server error", "error": str(e)}), 500

# -------------------------------
# Get Found Items Reported to Me (as owner)
# -------------------------------
@app.route('/found_items/reported_to_me', methods=['GET'])
@jwt_required()
def get_found_items_reported_to_me():
    try:
        current_user_email = get_jwt_identity()
        user = users_collection.find_one({"email": current_user_email})
        if not user:
            return jsonify({"msg": "User not found"}), 404

        user_id = user["custom_id"]
        
        # Get reports where current user is the owner
        reports = list(found_items_collection.find(
            {"owner_id": user_id},
            {"_id": 0, "evidence_image": 0}
        ).sort("created_at", -1))

        # Convert datetime objects to strings
        for report in reports:
            for key, value in report.items():
                if isinstance(value, datetime):
                    report[key] = value.isoformat()

        return jsonify({"reports": reports}), 200

    except Exception as e:
        print(f"Error fetching found items reported to me: {e}")
        return jsonify({"msg": "Internal server error", "error": str(e)}), 500

# -------------------------------
# Update Found Item Status
# -------------------------------
@app.route('/found_items/<report_id>/status', methods=['PUT'])
@jwt_required()
def update_found_item_status(report_id):
    try:
        current_user_email = get_jwt_identity()
        data = request.get_json()
        
        new_status = data.get('status')
        valid_statuses = ['reported', 'contacted', 'returned', 'closed']
        
        if new_status not in valid_statuses:
            return jsonify({"msg": f"Invalid status. Must be one of: {valid_statuses}"}), 400

        # Find the report
        report = found_items_collection.find_one({"report_id": report_id})
        if not report:
            return jsonify({"msg": "Report not found"}), 404

        # Verify user is either finder or owner
        user = users_collection.find_one({"email": current_user_email})
        user_id = user["custom_id"]
        
        if user_id not in [report['finder_id'], report['owner_id']]:
            return jsonify({"msg": "Not authorized to update this report"}), 403

        # Update status
        found_items_collection.update_one(
            {"report_id": report_id},
            {
                "$set": {
                    "status": new_status,
                    "updated_at": datetime.utcnow()
                }
            }
        )

        # Notify the other party about status change
        other_party_id = report['owner_id'] if user_id == report['finder_id'] else report['finder_id']
        socketio.emit('found_item_status_updated', {
            'report_id': report_id,
            'new_status': new_status,
            'updated_by': user_id,
            'timestamp': datetime.utcnow().isoformat()
        }, room=other_party_id)

        return jsonify({
            "msg": f"Status updated to {new_status}",
            "report_id": report_id,
            "new_status": new_status
        }), 200

    except Exception as e:
        print(f"Error updating found item status: {e}")
        return jsonify({"msg": "Internal server error", "error": str(e)}), 500

# -------------------------------
# WebSocket event for joining user rooms
# -------------------------------
@socketio.on('join_user_room')
def handle_join_user_room(data):
    try:
        user_id = data.get('user_id')
        if user_id:
            join_room(user_id)
            print(f"User joined their room: {user_id}")
    except Exception as e:
        print(f"Error in join_user_room: {e}")

# -------------------------------
# Run the server with SocketIO
# -------------------------------
if __name__ == '__main__':
    print("Starting Flask-SocketIO server with eventlet WSGI...")
    import eventlet
    import eventlet.wsgi
    eventlet.wsgi.server(eventlet.listen(('0.0.0.0', 8000)), app)
