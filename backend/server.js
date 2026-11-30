const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();

const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '../frontend')));

// Health + DB check
app.get('/api/health', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'ok', database: 'Community_db connected' });
  } catch (err) {
    res.status(500).json({ status: 'error', error: err.message });
  }
});

// Get all courses
app.get('/api/courses', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT course_id, course_title, category, description, difficulty_level FROM Courses ORDER BY course_id'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get volunteers list for booking page
app.get('/api/volunteers', async (req, res) => {
  try {
    const [rows] = await db.query(
      "SELECT user_id, full_name, preferred_identity FROM Users WHERE role = 'Volunteer' ORDER BY full_name"
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Create an appointment
app.post('/api/appointments', async (req, res) => {
  const { beneficiary_id, volunteer_id, slot_time, session_topic } = req.body;

  if (!beneficiary_id || !volunteer_id || !slot_time || !session_topic) {
    return res.status(400).json({ error: 'All appointment fields are required.' });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO Appointments (beneficiary_id, volunteer_id, slot_time, session_topic) VALUES (?, ?, ?, ?)',
      [beneficiary_id, volunteer_id, slot_time, session_topic]
    );
    res.status(201).json({ appointment_id: result.insertId, message: 'Appointment booked.' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Admin summary stats
app.get('/api/admin/summary', async (req, res) => {
  try {
    const [rows] = await db.query(`
      SELECT 
        (SELECT COUNT(*) FROM Users WHERE role = 'Beneficiary') AS total_beneficiaries,
        (SELECT COUNT(*) FROM Users WHERE role = 'Volunteer') AS total_volunteers,
        (SELECT COUNT(*) FROM Courses) AS total_courses,
        (SELECT COUNT(*) FROM Appointments WHERE status = 'Completed') AS completed_sessions,
        (SELECT ROUND(AVG(rating), 2) FROM Feedback) AS avg_rating
    `);
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});