require("dotenv").config();
const express = require("express");
const { Pool } = require("pg");
const cors = require("cors");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const app = express();
app.use(cors());
app.use(express.json());

// Database connection
const pool = new Pool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    database: process.env.DB_NAME,
    password: process.env.DB_PASSWORD,
    port: process.env.DB_PORT,
    ssl: { rejectUnauthorized: false }
});

app.get("/", (req, res) => {
    res.send("Welcome to the Node.js Backend!");
});

// JWT Token generation
const generateToken = (userId, role) => {
    return jwt.sign({ sub: userId, role }, process.env.SECRET_KEY, { expiresIn: "1d" });
};

// Middleware to verify token
const authenticateToken = (req, res, next) => {
    const token = req.headers["authorization"];
    if (!token) {
        return res.status(403).json({ success: false, message: "Access denied. No token provided." });
    }

    try {
        const decoded = jwt.verify(token, process.env.SECRET_KEY);
        req.user = decoded;
        next();
    } catch (error) {
        res.status(401).json({ success: false, message: "Invalid or expired token" });
    }
};

// Signup API
app.post("/api/signup", async (req, res) => {
    const { name, username, email, password, role } = req.body;
    const table = role === "caretaker" ? "caretaker" : "students";

    try {
        const query = `INSERT INTO ${table} (name, username, email, password) VALUES ($1, $2, $3, $4) RETURNING id;`;
        const values = [name, username, email, password]; // store plain text password
        const result = await pool.query(query, values);

        res.status(201).json({
            success: true,
            message: `${role} registered successfully`,
            userId: result.rows[0].id
        });
    } catch (error) {
        if (error.code === "23505") {
            res.status(400).json({ success: false, message: "Username or email already exists" });
        } else {
            res.status(500).json({ success: false, message: "Internal server error during signup" });
        }
    }
});

// Login API
app.post("/api/login", async (req, res) => {
    const { username, password, role } = req.body;
    const table = role === "caretaker" ? "caretaker" : "students";

    try {
        const userQuery = `SELECT * FROM ${table} WHERE username = $1`;
        const userResult = await pool.query(userQuery, [username]);

        if (userResult.rows.length === 0) {
            return res.status(400).json({ success: false, message: "Invalid username or password" });
        }

        const user = userResult.rows[0];
        if (password !== user.password) {
            return res.status(400).json({ success: false, message: "Invalid username or password" });
        }

        const token = generateToken(user.username, role);
        res.json({ success: true, message: "Login successful", token });
    } catch (error) {
        res.status(500).json({ success: false, message: "Internal server error during login" });
    }
});

// Get user info
app.get("/api/user-info", authenticateToken, async (req, res) => {
    const userId = req.user.sub;
    const role = req.user.role;
    const table = role === "caretaker" ? "caretaker" : "students";

    try {
        const userQuery = `SELECT id, name, username, email FROM ${table} WHERE id = $1`;
        const result = await pool.query(userQuery, [userId]);

        if (result.rows.length === 0) {
            return res.status(404).json({ success: false, message: "User not found" });
        }

        res.json({ success: true, user: result.rows[0] });
    } catch (error) {
        res.status(500).json({ success: false, message: "Error fetching user data" });
    }
});

// ================= STRESS MONITORING SECTION =================

let latestStressData = { bpm: 0, stress: 'Unknown' };

// POST: ESP32 sends stress data
app.post("/uploadStressData", (req, res) => {
    const { bpm, stress } = req.body;

    if (!bpm || !stress) {
        return res.status(400).json({ success: false, message: "BPM and stress level are required" });
    }

    latestStressData = { bpm, stress };
    console.log(`Received from ESP32 → BPM: ${bpm}, Stress: ${stress}`);
    res.status(200).json({ success: true, message: "Data received successfully" });
});

// GET: Flutter app fetches latest stress level
app.get("/getStressLevel", (req, res) => {
    res.status(200).json({
        bpm: latestStressData.bpm,
        stressLevel: latestStressData.stress
    });
});

// ============================================================

// Start server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log(`🚀 Server running on port ${PORT}`);
});