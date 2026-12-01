const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();

const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;
const ADMIN_PASSCODE = process.env.ADMIN_PASSCODE || 'mosaic2026';

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '../frontend')));

function isAdminAuthorized(req) {
  const code = req.headers['x-admin-passcode'] || req.query.passcode;
  return code === ADMIN_PASSCODE;
}

app.get('/api/health', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'ok', database: 'Community_db connected' });
  } catch (err) {
    res.status(500).json({ status: 'error', error: err.message });
  }
});

app.get('/api/courses', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT course_id, course_title, category, description, difficulty_level, schedule FROM Courses ORDER BY course_id'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/beneficiaries', async (req, res) => {
  try {
    const [rows] = await db.query(
      "SELECT user_id, full_name, email, preferred_identity FROM Users WHERE role = 'Beneficiary' ORDER BY user_id"
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Sign up a new Beneficiary in Users
app.post('/api/beneficiaries/signup', async (req, res) => {
  const { full_name, email, password, phone, preferred_identity } = req.body;

  if (!full_name || !email) {
    return res.status(400).json({ error: 'Full name and email are required.' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const cleanName = String(full_name).trim();
    const cleanEmail = String(email).trim().toLowerCase();
    const cleanPassword = password && String(password).trim() ? String(password).trim() : 'member_pass_default';
    const cleanPhone = phone && String(phone).trim() ? String(phone).trim() : null;
    const cleanIdentity =
      preferred_identity && String(preferred_identity).trim()
        ? String(preferred_identity).trim()
        : 'Undisclosed';

    const [result] = await conn.query(
      `INSERT INTO Users (full_name, email, password, role, phone, preferred_identity)
       VALUES (?, ?, ?, 'Beneficiary', ?, ?)`,
      [cleanName, cleanEmail, cleanPassword, cleanPhone, cleanIdentity]
    );

    await conn.commit();

    res.status(201).json({
      user_id: result.insertId,
      full_name: cleanName,
      email: cleanEmail,
      role: 'Beneficiary',
      preferred_identity: cleanIdentity,
      message: 'Beneficiary account created.'
    });
  } catch (err) {
    await conn.rollback();
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'That email is already registered.' });
    }
    res.status(400).json({ error: err.message });
  } finally {
    conn.release();
  }
});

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

// Book appointment inside a transaction with SAVEPOINT + FOR UPDATE
app.post('/api/appointments', async (req, res) => {
  const { beneficiary_id, volunteer_id, slot_time, session_topic, notes } = req.body;

  if (!beneficiary_id || !volunteer_id || !slot_time || !session_topic) {
    return res.status(400).json({ error: 'All appointment fields are required.' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [volRows] = await conn.query(
      "SELECT user_id FROM Users WHERE user_id = ? AND role = 'Volunteer' FOR UPDATE",
      [Number(volunteer_id)]
    );
    if (volRows.length === 0) {
      throw new Error('Selected volunteer does not exist.');
    }

    const baseTopic = String(session_topic).trim();
    const [result] = await conn.query(
      'INSERT INTO Appointments (beneficiary_id, volunteer_id, slot_time, session_topic) VALUES (?, ?, ?, ?)',
      [Number(beneficiary_id), Number(volunteer_id), slot_time, baseTopic.slice(0, 150)]
    );

    await conn.query('SAVEPOINT sp_notes');
    if (notes && String(notes).trim()) {
      const cleanNote = String(notes).trim();
      if (cleanNote.length > 120) {
        await conn.query('ROLLBACK TO SAVEPOINT sp_notes');
      } else {
        const combined = `${baseTopic} — ${cleanNote}`.slice(0, 150);
        await conn.query(
          'UPDATE Appointments SET session_topic = ? WHERE appointment_id = ?',
          [combined, result.insertId]
        );
      }
    }

    await conn.commit();
    res.status(201).json({
      appointment_id: result.insertId,
      message: 'Appointment booked.'
    });
  } catch (err) {
    await conn.rollback();
    res.status(400).json({ error: err.message });
  } finally {
    conn.release();
  }
});

// Submit session feedback (rating 1-5) inside a transaction
app.post('/api/feedback', async (req, res) => {
  const { appointment_id, rating, comments } = req.body;
  const numericRating = Number(rating);

  if (!appointment_id || !Number.isInteger(numericRating) || numericRating < 1 || numericRating > 5) {
    return res.status(400).json({ error: 'Valid appointment_id and rating (1 to 5) are required.' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [appts] = await conn.query(
      'SELECT appointment_id FROM Appointments WHERE appointment_id = ?',
      [Number(appointment_id)]
    );
    if (appts.length === 0) {
      throw new Error('Appointment ID not found.');
    }

    const [result] = await conn.query(
      'INSERT INTO Feedback (appointment_id, rating, comments) VALUES (?, ?, ?)',
      [Number(appointment_id), numericRating, comments ? String(comments).trim() : null]
    );

    await conn.commit();
    res.status(201).json({
      feedback_id: result.insertId,
      message: 'Feedback submitted.'
    });
  } catch (err) {
    await conn.rollback();
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Feedback already submitted for this appointment.' });
    }
    res.status(400).json({ error: err.message });
  } finally {
    conn.release();
  }
});


// Enroll beneficiary in a course inside a transaction
app.post('/api/enrollments', async (req, res) => {
  const beneficiaryId = req.body.beneficiary_id ?? req.body.user_id;
  const { course_id } = req.body;

  if (!beneficiaryId || !course_id) {
    return res.status(400).json({ error: 'beneficiary_id and course_id are required.' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [result] = await conn.query(
      'INSERT INTO Enrollments (beneficiary_id, course_id, enrollment_date) VALUES (?, ?, CURDATE())',
      [Number(beneficiaryId), Number(course_id)]
    );

    await conn.commit();
    res.status(201).json({
      enrollment_id: result.insertId,
      message: 'Enrolled successfully.'
    });
  } catch (err) {
    await conn.rollback();
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'This user is already enrolled in this course.' });
    }
    res.status(500).json({ error: err.message });
  } finally {
    conn.release();
  }
});

app.post('/api/admin/auth', (req, res) => {
  const { passcode } = req.body || {};
  if (passcode === ADMIN_PASSCODE) {
    return res.json({ authorized: true, passcode: ADMIN_PASSCODE });
  }
  return res.status(401).json({ authorized: false, error: 'Invalid admin passcode.' });
});

app.get('/api/admin/summary', async (req, res) => {
  if (!isAdminAuthorized(req)) {
    return res.status(401).json({ error: 'Admin passcode required.' });
  }

  try {
    const [summaryRows] = await db.query(`
      SELECT
        (SELECT COUNT(*) FROM Users WHERE role = 'Beneficiary') AS total_beneficiaries,
        (SELECT COUNT(*) FROM Users WHERE role = 'Volunteer') AS total_volunteers,
        (SELECT COUNT(*) FROM Courses) AS total_courses,
        (SELECT COUNT(*) FROM Enrollments) AS total_enrollments,
        (SELECT COUNT(*) FROM Appointments WHERE status = 'Completed') AS completed_sessions,
        (SELECT ROUND(AVG(rating), 2) FROM Feedback) AS avg_rating
    `);

    const [volunteerRows] = await db.query(`
      SELECT
        v.full_name,
        v.preferred_identity,
        COUNT(a.appointment_id) AS total_sessions,
        ROUND(AVG(f.rating), 2) AS avg_rating
      FROM Users v
      LEFT JOIN Appointments a ON v.user_id = a.volunteer_id
      LEFT JOIN Feedback f ON a.appointment_id = f.appointment_id
      WHERE v.role = 'Volunteer'
      GROUP BY v.user_id, v.full_name, v.preferred_identity
      ORDER BY v.user_id
    `);

    res.json({
      ...summaryRows[0],
      volunteers: volunteerRows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});