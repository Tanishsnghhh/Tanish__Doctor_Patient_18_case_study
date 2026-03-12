// ================================================================
//  backend/server.js
//  Doctor Appointment Booking App — REST API Server (MongoDB)
// ================================================================
//
//  HOW TO RUN:
//    cd backend
//    npm install
//    node server.js          ← production
//    npm run dev             ← development (nodemon auto-restart)
//
//  REQUIRES: MongoDB running locally on port 27017
//    macOS:  brew services start mongodb-community
//    Ubuntu: sudo systemctl start mongod
//
//  BASE URL: http://localhost:3000
//
//  PUBLIC ENDPOINTS:
//    GET  /health                → Server + DB health check
//    GET  /users                 → Doctor list (JSONPlaceholder compat)
//    GET  /doctors               → Doctor list (supports ?search=)
//    GET  /doctors/:id           → Single doctor
//    POST /auth/register         → Register a new user
//    POST /auth/login            → Login and receive JWT
//
//  PROTECTED ENDPOINTS (require Authorization: Bearer <token>):
//    POST   /appointments        → Book appointment (stored in MongoDB)
//    GET    /appointments        → Get current user's appointments
//    DELETE /appointments/:id    → Delete a specific appointment
// ================================================================

require('dotenv').config();

const express   = require('express');
const cors      = require('cors');
const mongoose  = require('mongoose');
const bcrypt    = require('bcryptjs');
const jwt       = require('jsonwebtoken');

const User               = require('./models/User');
const Doctor             = require('./models/Doctor');
const DoctorAvailability = require('./models/DoctorAvailability');
const Appointment        = require('./models/Appointment');
const Review             = require('./models/Review');
const authMiddleware     = require('./middleware/auth');

const app  = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// ================================================================
//  DATABASE CONNECTION
// ================================================================
mongoose
  .connect(process.env.MONGO_URI)
  .then(() => console.log('  ✅  MongoDB connected:', process.env.MONGO_URI))
  .catch((err) => {
    console.error('  ❌  MongoDB connection error:', err.message);
    process.exit(1);
  });

// ================================================================
//  STATIC DOCTOR DATA  (unchanged — no DB needed for doctors)
// ================================================================
const doctors = [
  {
    id: 1,
    name: 'Dr. Alice Sharma',
    company: { bs: 'Cardiology' },
    specialization: 'Cardiology',
    experience: 12,
    rating: 4.8,
    description:
      'Dr. Sharma is a leading interventional cardiologist with 12 years '
      + 'of experience in complex cardiac procedures and preventive cardiology.',
  },
  {
    id: 2,
    name: 'Dr. Bob Patel',
    company: { bs: 'Orthopedics' },
    specialization: 'Orthopedics',
    experience: 9,
    rating: 4.5,
    description:
      'Dr. Patel specialises in joint replacement surgery and sports-injury '
      + 'rehabilitation, helping patients regain full mobility.',
  },
  {
    id: 3,
    name: 'Dr. Carol Nair',
    company: { bs: 'Dermatology' },
    specialization: 'Dermatology',
    experience: 7,
    rating: 4.6,
    description:
      'Dr. Nair is a board-certified dermatologist with expertise in '
      + 'skin disorders, cosmetic dermatology, and laser treatments.',
  },
  {
    id: 4,
    name: 'Dr. David Mehta',
    company: { bs: 'Neurology' },
    specialization: 'Neurology',
    experience: 15,
    rating: 4.9,
    description:
      'Dr. Mehta is a renowned neurologist specialising in epilepsy, '
      + "Parkinson's disease, and complex movement disorders.",
  },
  {
    id: 5,
    name: 'Dr. Eva Singh',
    company: { bs: 'Pediatrics' },
    specialization: 'Pediatrics',
    experience: 10,
    rating: 4.7,
    description:
      'Dr. Singh is a compassionate pediatrician dedicated to the health '
      + 'and development of children from newborn through adolescence.',
  },
  {
    id: 6,
    name: 'Dr. Frank Rao',
    company: { bs: 'General Medicine' },
    specialization: 'General Medicine',
    experience: 6,
    rating: 4.3,
    description:
      'Dr. Rao provides comprehensive primary care, preventive health '
      + 'services, and management of chronic diseases.',
  },
  {
    id: 7,
    name: 'Dr. Grace Iyer',
    company: { bs: 'Gynecology' },
    specialization: 'Gynecology',
    experience: 11,
    rating: 4.8,
    description:
      'Dr. Iyer is an experienced gynecologist specialising in maternal '
      + 'health, high-risk pregnancies, and reproductive endocrinology.',
  },
  {
    id: 8,
    name: 'Dr. Henry Kumar',
    company: { bs: 'Ophthalmology' },
    specialization: 'Ophthalmology',
    experience: 8,
    rating: 4.4,
    description:
      'Dr. Kumar is an eye specialist with expertise in cataract surgery, '
      + 'LASIK correction, and management of glaucoma and retinal diseases.',
  },
  {
    id: 9,
    name: 'Dr. Irene Desai',
    company: { bs: 'Psychiatry' },
    specialization: 'Psychiatry',
    experience: 13,
    rating: 4.7,
    description:
      'Dr. Desai is a psychiatrist with deep expertise in anxiety, '
      + 'depression, PTSD, and cognitive-behavioural therapy.',
  },
  {
    id: 10,
    name: 'Dr. James Rajan',
    company: { bs: 'ENT' },
    specialization: 'ENT (Ear, Nose & Throat)',
    experience: 5,
    rating: 4.2,
    description:
      'Dr. Rajan provides expert care for ear, nose, and throat conditions '
      + 'including sinusitis, hearing loss, and head & neck surgery.',
  },
];

// ================================================================
//  HELPERS
// ================================================================

/** Sign a JWT for the given userId (patient). */
function signToken(userId) {
  return jwt.sign(
    { userId: userId.toString(), role: 'patient' },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' },
  );
}

/** Sign a JWT for the given doctorId. */
function signDoctorToken(doctorId) {
  return jwt.sign(
    { userId: doctorId.toString(), role: 'doctor' },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' },
  );
}

// ================================================================
//  PUBLIC ROUTES
// ================================================================

// ── Health check ─────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({
    status:    'ok',
    db:        mongoose.connection.readyState === 1 ? 'connected' : 'disconnected',
    uptime:    `${Math.floor(process.uptime())}s`,
    timestamp: new Date().toISOString(),
  });
});

// ── GET /users  (alias for /doctors — backward compat) ───────────
app.get('/users', async (_req, res) => {
  try {
    const results = await Doctor.find({ isActive: true }).select('-password').sort({ rating: -1 });
    res.json(results);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch doctors' });
  }
});

// ── GET /doctors ──────────────────────────────────────────────────
//    Returns all verified/active doctors from MongoDB.
//    Supports optional ?search= and ?specialization= query params.
app.get('/doctors', async (req, res) => {
  try {
    const filter = { isActive: true };
    const { search, specialization } = req.query;

    if (specialization && specialization !== 'All') {
      filter.specialization = specialization;
    }

    let query = Doctor.find(filter).select('-password');

    if (search) {
      const q = search.toLowerCase();
      query = Doctor.find({
        ...filter,
        $or: [
          { fullName:       { $regex: q, $options: 'i' } },
          { specialization: { $regex: q, $options: 'i' } },
          { hospitalAffiliation: { $regex: q, $options: 'i' } },
        ],
      }).select('-password');
    }

    const results = await query.sort({ rating: -1 });
    res.json(results);
  } catch (err) {
    console.error('GET /doctors error:', err);
    res.status(500).json({ error: 'Failed to fetch doctors' });
  }
});

// ── GET /doctors/:id ──────────────────────────────────────────────
app.get('/doctors/:id', async (req, res) => {
  try {
    const doctor = await Doctor.findById(req.params.id).select('-password');
    if (!doctor) return res.status(404).json({ error: 'Doctor not found' });
    res.json(doctor);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch doctor' });
  }
});

// ── POST /auth/register ───────────────────────────────────────────
//    Creates a new user (patient) account and returns a JWT.
//    Body: { name, email, password, phoneNumber?, gender?, dateOfBirth?,
//            bloodGroup?, city?, state?, country?, pincode?,
//            emergencyContactName?, emergencyContactPhone?,
//            medicalHistory?, allergies? }
app.post('/auth/register', async (req, res) => {
  try {
    const {
      name, email, password,
      phoneNumber, gender, dateOfBirth, bloodGroup,
      city, state, country, pincode,
      emergencyContactName, emergencyContactPhone,
      medicalHistory, allergies,
    } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({ error: 'name, email and password are required' });
    }
    if (password.length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters' });
    }

    const existing = await User.findOne({ email: email.toLowerCase().trim() });
    if (existing) {
      return res.status(409).json({ error: 'Email is already registered' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const user = await User.create({
      name:  name.trim(),
      email: email.toLowerCase().trim(),
      passwordHash,
      phoneNumber:  phoneNumber  || '',
      gender:       gender       || '',
      dateOfBirth:  dateOfBirth  ? new Date(dateOfBirth) : undefined,
      bloodGroup:   bloodGroup   || '',
      address: {
        city:    city    || '',
        state:   state   || '',
        country: country || 'India',
        pincode: pincode || '',
      },
      emergencyContact: {
        name:  emergencyContactName  || '',
        phone: emergencyContactPhone || '',
      },
      medicalHistory: medicalHistory || '',
      allergies:      Array.isArray(allergies) ? allergies : [],
    });

    const token = signToken(user._id);
    res.status(201).json({
      token,
      role: 'patient',
      user: {
        _id: user._id, name: user.name, email: user.email,
        phoneNumber: user.phoneNumber, gender: user.gender,
      },
    });
  } catch (err) {
    console.error('Register error:', err);
    res.status(500).json({ error: 'Server error during registration' });
  }
});

// ── POST /auth/login ──────────────────────────────────────────────
//    Authenticates a user and returns a JWT.
//    Body: { email, password }
//    Returns: { token, user: { _id, name, email } }
app.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: 'email and password are required' });
    }

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const match = await bcrypt.compare(password, user.passwordHash);
    if (!match) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const token = signToken(user._id);
    res.json({
      token,
      role: 'patient',
      user: { _id: user._id, name: user.name, email: user.email },
    });
  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ error: 'Server error during login' });
  }
});

// ================================================================
//  PROTECTED APPOINTMENT ROUTES  (JWT required)
// ================================================================

// ── POST /appointments ────────────────────────────────────────────
//    Books a new appointment for the logged-in user in MongoDB.
app.post('/appointments', authMiddleware, async (req, res) => {
  try {
    const {
      doctorId, doctorName, patientName, date, time, symptoms,
      age, gender, bloodGroup, medicalHistory,
      hasMedicalInsurance, insuranceProvider, emergencyContact,
    } = req.body;

    if (!doctorName || !patientName || !date || !time) {
      return res.status(400).json({
        error: 'doctorName, patientName, date and time are required',
      });
    }

    const appt = await Appointment.create({
      userId:      req.userId,
      doctorId:    doctorId || null,
      doctorName,
      patientName,
      date,
      time,
      symptoms:             symptoms             || '',
      age:                  age                  || undefined,
      gender:               gender               || undefined,
      bloodGroup:           bloodGroup           || undefined,
      medicalHistory:       medicalHistory       || '',
      hasMedicalInsurance:  hasMedicalInsurance  || false,
      insuranceProvider:    insuranceProvider    || '',
      emergencyContact:     emergencyContact     || '',
    });

    res.status(201).json(appt);
  } catch (err) {
    console.error('Book appointment error:', err);
    res.status(500).json({ error: 'Server error while booking appointment' });
  }
});

// ── GET /appointments ─────────────────────────────────────────────
//    • Patient (role='patient'): returns their own bookings (userId)
//    • Doctor  (role='doctor'):  returns appointments booked with them (doctorId)
app.get('/appointments', authMiddleware, async (req, res) => {
  try {
    const query = req.role === 'doctor'
      ? { doctorId: req.userId }   // doctor sees their own appointments
      : { userId:   req.userId };  // patient sees their own appointments

    const appts = await Appointment
      .find(query)
      .sort({ date: 1, time: 1 }); // upcoming-first for doctors

    res.json(appts);
  } catch (err) {
    console.error('Fetch appointments error:', err);
    res.status(500).json({ error: 'Server error while fetching appointments' });
  }
});

// ── DELETE /appointments/:id ──────────────────────────────────────
//    Deletes a specific appointment owned by the logged-in user.
app.delete('/appointments/:id', authMiddleware, async (req, res) => {
  try {
    const appt = await Appointment.findOneAndDelete({
      _id:    req.params.id,
      userId: req.userId,
    });

    if (!appt) {
      return res.status(404).json({ error: 'Appointment not found' });
    }

    res.json({ message: 'Appointment deleted', id: req.params.id });
  } catch (err) {
    console.error('Delete appointment error:', err);
    res.status(500).json({ error: 'Server error while deleting appointment' });
  }
});

// ── PATCH /appointments/:id/complete ─────────────────────────────
//    Doctor marks an appointment as completed.
//    Only the doctor who owns the appointment (via doctorId) can do this.
app.patch('/appointments/:id/complete', authMiddleware, async (req, res) => {
  try {
    if (req.role !== 'doctor') {
      return res.status(403).json({ error: 'Only doctors can mark appointments complete' });
    }

    const appt = await Appointment.findOneAndUpdate(
      { _id: req.params.id, doctorId: req.userId },
      { status: 'completed' },
      { new: true },
    );

    if (!appt) {
      return res.status(404).json({ error: 'Appointment not found' });
    }

    res.json(appt);
  } catch (err) {
    console.error('Complete appointment error:', err);
    res.status(500).json({ error: 'Server error while completing appointment' });
  }
});

// ================================================================
//  DOCTOR AUTH ROUTES
// ================================================================

// ── POST /auth/doctor/register ────────────────────────────────────
//    Registers a new doctor account.
//    Body: { fullName, email, password, phoneNumber, gender?,
//            medicalLicenseNumber, specialization, experienceYears?,
//            hospitalAffiliation?, consultationFee?, bio?,
//            languagesSpoken?, clinicAddress? }
//    Returns: { token, role:'doctor', doctor: { _id, fullName, email, ... } }
app.post('/auth/doctor/register', async (req, res) => {
  try {
    const {
      fullName, email, password, phoneNumber, gender,
      medicalLicenseNumber, specialization, experienceYears,
      hospitalAffiliation, consultationFee, bio,
      languagesSpoken, clinicAddress, dateOfBirth,
    } = req.body;

    if (!fullName || !email || !password || !phoneNumber || !medicalLicenseNumber || !specialization) {
      return res.status(400).json({
        error: 'fullName, email, password, phoneNumber, medicalLicenseNumber and specialization are required',
      });
    }
    if (password.length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters' });
    }

    const existing = await Doctor.findOne({
      $or: [
        { email: email.toLowerCase().trim() },
        { medicalLicenseNumber: medicalLicenseNumber.trim() },
      ],
    });
    if (existing) {
      const field = existing.email === email.toLowerCase().trim()
        ? 'Email'
        : 'Medical license number';
      return res.status(409).json({ error: `${field} is already registered` });
    }

    const doctor = await Doctor.create({
      fullName:             fullName.trim(),
      email:                email.toLowerCase().trim(),
      password,                        // hashed by pre-save hook in Doctor model
      phoneNumber:          phoneNumber.trim(),
      gender:               gender || undefined,
      dateOfBirth:          dateOfBirth ? new Date(dateOfBirth) : undefined,
      medicalLicenseNumber: medicalLicenseNumber.trim(),
      specialization,
      experienceYears:      experienceYears || 0,
      hospitalAffiliation:  hospitalAffiliation || '',
      consultationFee:      consultationFee || 0,
      bio:                  bio || '',
      languagesSpoken:      Array.isArray(languagesSpoken) ? languagesSpoken : ['English'],
      clinicAddress:        clinicAddress || {},
    });

    const token = signDoctorToken(doctor._id);
    res.status(201).json({
      token,
      role: 'doctor',
      doctor: {
        _id:                  doctor._id,
        fullName:             doctor.fullName,
        email:                doctor.email,
        specialization:       doctor.specialization,
        medicalLicenseNumber: doctor.medicalLicenseNumber,
        verificationStatus:   doctor.verificationStatus,
      },
    });
  } catch (err) {
    console.error('Doctor register error:', err);
    if (err.code === 11000) {
      return res.status(409).json({ error: 'Email or license number already registered' });
    }
    res.status(500).json({ error: 'Server error during doctor registration' });
  }
});

// ── POST /auth/doctor/login ───────────────────────────────────────
//    Authenticates a doctor and returns a JWT.
//    Body: { email, password }
//    Returns: { token, role:'doctor', doctor: { _id, fullName, email, ... } }
app.post('/auth/doctor/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: 'email and password are required' });
    }

    // Must explicitly select password (select:false in schema)
    const doctor = await Doctor.findOne({ email: email.toLowerCase().trim() }).select('+password');
    if (!doctor) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const match = await doctor.comparePassword(password);
    if (!match) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const token = signDoctorToken(doctor._id);
    res.json({
      token,
      role: 'doctor',
      doctor: {
        _id:                  doctor._id,
        fullName:             doctor.fullName,
        email:                doctor.email,
        specialization:       doctor.specialization,
        experienceYears:      doctor.experienceYears,
        rating:               doctor.rating,
        verificationStatus:   doctor.verificationStatus,
        consultationFee:      doctor.consultationFee,
      },
    });
  } catch (err) {
    console.error('Doctor login error:', err);
    res.status(500).json({ error: 'Server error during doctor login' });
  }
});

// ── GET /auth/doctor/profile ──────────────────────────────────────
//    Returns the logged-in doctor's full profile.
app.get('/auth/doctor/profile', authMiddleware, async (req, res) => {
  try {
    const doctor = await Doctor.findById(req.userId);
    if (!doctor) return res.status(404).json({ error: 'Doctor not found' });
    res.json(doctor);
  } catch (err) {
    res.status(500).json({ error: 'Server error fetching doctor profile' });
  }
});

// ================================================================
//  DOCTOR AVAILABILITY ROUTES
// ================================================================

// ── POST /availability ────────────────────────────────────────────
//    Set / update availability for one day. Upserts by doctorId+day.
app.post('/availability', authMiddleware, async (req, res) => {
  try {
    const { dayOfWeek, startTime, endTime, slotDuration } = req.body;

    if (!dayOfWeek || !startTime || !endTime) {
      return res.status(400).json({ error: 'dayOfWeek, startTime and endTime are required' });
    }

    // Auto-generate slots from startTime → endTime every slotDuration mins
    const slots = [];
    const [sh, sm] = startTime.split(':').map(Number);
    const [eh, em] = endTime.split(':').map(Number);
    const duration = slotDuration || 30;
    let current = sh * 60 + sm;
    const end    = eh * 60 + em;
    while (current < end) {
      const h = String(Math.floor(current / 60)).padStart(2, '0');
      const m = String(current % 60).padStart(2, '0');
      slots.push(`${h}:${m}`);
      current += duration;
    }

    const avail = await DoctorAvailability.findOneAndUpdate(
      { doctorId: req.userId, dayOfWeek },
      { doctorId: req.userId, dayOfWeek, startTime, endTime, slotDuration: duration, availableSlots: slots },
      { upsert: true, returnDocument: 'after', runValidators: true },
    );
    res.status(201).json(avail);
  } catch (err) {
    console.error('Availability error:', err);
    res.status(500).json({ error: 'Server error setting availability' });
  }
});

// ── GET /availability/:doctorId ───────────────────────────────────
//    Returns all availability schedules for a given doctor.
app.get('/availability/:doctorId', async (req, res) => {
  try {
    const avail = await DoctorAvailability.find({ doctorId: req.params.doctorId });
    res.json(avail);
  } catch (err) {
    res.status(500).json({ error: 'Server error fetching availability' });
  }
});

// ================================================================
//  REVIEWS ROUTES
// ================================================================

// ── POST /reviews ─────────────────────────────────────────────────
//    Submit a rating + comment for a doctor (patient only).
app.post('/reviews', authMiddleware, async (req, res) => {
  try {
    const { doctorId, rating, comment } = req.body;
    if (!doctorId || !rating) {
      return res.status(400).json({ error: 'doctorId and rating are required' });
    }
    const review = await Review.create({
      doctorId, patientId: req.userId, rating, comment: comment || '',
    });
    res.status(201).json(review);
  } catch (err) {
    if (err.code === 11000) {
      return res.status(409).json({ error: 'You have already reviewed this doctor' });
    }
    res.status(500).json({ error: 'Server error submitting review' });
  }
});

// ── GET /reviews/:doctorId ────────────────────────────────────────
//    Returns all reviews for a given doctor.
app.get('/reviews/:doctorId', async (req, res) => {
  try {
    const reviews = await Review
      .find({ doctorId: req.params.doctorId })
      .populate('patientId', 'name')
      .sort({ createdAt: -1 });
    res.json(reviews);
  } catch (err) {
    res.status(500).json({ error: 'Server error fetching reviews' });
  }
});

// ── 404 catch-all ─────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: `Route ${req.method} ${req.path} not found` });
});

// ================================================================
//  START SERVER
// ================================================================
app.listen(PORT, () => {
  console.log('\n╔══════════════════════════════════════════════════════╗');
  console.log('║   Doctor Appointment Booking API – Running (MongoDB)  ║');
  console.log('╚══════════════════════════════════════════════════════╝');
  console.log(`\n  Base URL : http://localhost:${PORT}\n`);
  console.log('  GET    /health                      → Health check');
  console.log('  GET    /doctors                     → Doctor list');
  console.log('  ── Patient Auth ─────────────────────────────────────');
  console.log('  POST   /auth/register               → Patient register → JWT');
  console.log('  POST   /auth/login                  → Patient login → JWT');
  console.log('  ── Doctor Auth ──────────────────────────────────────');
  console.log('  POST   /auth/doctor/register        → Doctor register → JWT');
  console.log('  POST   /auth/doctor/login           → Doctor login → JWT');
  console.log('  GET    /auth/doctor/profile         → Doctor profile (protected)');
  console.log('  ── Protected (Bearer token) ─────────────────────────');
  console.log('  POST   /appointments                → Book appointment');
  console.log('  GET    /appointments                → My appointments');
  console.log('  DELETE /appointments/:id            → Delete appointment');
  console.log('  POST   /availability                → Set doctor availability');
  console.log('  GET    /availability/:doctorId      → Get doctor availability');
  console.log('  POST   /reviews                     → Submit review');
  console.log('  GET    /reviews/:doctorId           → Get doctor reviews\n');
});
