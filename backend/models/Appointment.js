// ================================================================
//  backend/models/Appointment.js
//  Doctor Appointment Booking App — Appointment Mongoose Model
// ================================================================
//  Links a patient (userId → User) to a doctor (doctorRef → Doctor
//  or doctorName for static doctors), with full status tracking.
// ================================================================

const mongoose = require('mongoose');

const appointmentSchema = new mongoose.Schema(
  {
    // ── Patient ref ───────────────────────────────────────────
    userId: {
      type:     mongoose.Schema.Types.ObjectId,
      ref:      'User',
      required: [true, 'userId is required'],
      index:    true,
    },

    // ── Doctor ref (ObjectId for registered doctors, name for static) ─
    doctorId: {
      type:  mongoose.Schema.Types.ObjectId,
      ref:   'Doctor',
      index: true,
      default: null,
    },
    doctorName: {
      type:     String,
      required: [true, 'doctorName is required'],
      trim:     true,
    },

    // ── Booking details ───────────────────────────────────────
    patientName: {
      type:     String,
      required: [true, 'patientName is required'],
      trim:     true,
    },
    date: {
      type:     String,           // ISO-8601 date string from Flutter
      required: [true, 'date is required'],
    },
    time: {
      type:     String,           // e.g. "10:00 AM"
      required: [true, 'time is required'],
    },
    symptoms: {
      type:    String,
      default: '',
      trim:    true,
    },

    // ── Extended patient details ──────────────────────────────
    age: {
      type: Number,
      min:  [1,  'Age must be at least 1'],
      max:  [120,'Age must be 120 or less'],
    },
    gender: {
      type: String,
      enum: ['Male', 'Female', 'Other'],
    },
    bloodGroup: {
      type: String,
      enum: ['A+','A-','B+','B-','AB+','AB-','O+','O-','Unknown'],
    },
    medicalHistory: {
      type:    String,
      default: '',
      trim:    true,
    },
    hasMedicalInsurance: {
      type:    Boolean,
      default: false,
    },
    insuranceProvider: {
      type:    String,
      default: '',
      trim:    true,
    },
    emergencyContact: {
      type:    String,
      default: '',
      trim:    true,
    },

    // ── Status tracking ───────────────────────────────────────
    status: {
      type:    String,
      enum:    ['pending', 'confirmed', 'completed', 'cancelled'],
      default: 'pending',
    },
    prescription: {
      type:    String,
      default: '',
      trim:    true,
    },
    paymentStatus: {
      type:    String,
      enum:    ['pending', 'paid'],
      default: 'pending',
    },
  },
  { timestamps: true },
);

// ── Indexes ───────────────────────────────────────────────────────
appointmentSchema.index({ userId: 1, createdAt: -1 });
appointmentSchema.index({ doctorId: 1, date: 1 });

module.exports = mongoose.model('Appointment', appointmentSchema);
