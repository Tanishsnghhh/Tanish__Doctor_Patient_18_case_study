// ================================================================
//  backend/models/User.js  (Patient)
//  Doctor Appointment Booking App — Patient / User Mongoose Model
// ================================================================

const mongoose = require('mongoose');

const addressSchema = new mongoose.Schema(
  {
    city:    { type: String, trim: true, default: '' },
    state:   { type: String, trim: true, default: '' },
    country: { type: String, trim: true, default: 'India' },
    pincode: { type: String, trim: true, default: '' },
  },
  { _id: false },
);

const userSchema = new mongoose.Schema(
  {
    // ── Identity ──────────────────────────────────────────────
    name: {
      type:      String,
      required:  [true, 'Full name is required'],
      trim:      true,
      minlength: 2,
      maxlength: 60,
    },
    email: {
      type:      String,
      required:  [true, 'Email is required'],
      unique:    true,
      lowercase: true,
      trim:      true,
      index:     true,
      match:     [/^\S+@\S+\.\S+$/, 'Please enter a valid email'],
    },
    passwordHash: {
      type:     String,
      required: [true, 'Password is required'],
    },

    // ── Extended patient profile ───────────────────────────────
    phoneNumber: {
      type:  String,
      trim:  true,
      default: '',
    },
    gender: {
      type: String,
      enum: ['Male', 'Female', 'Other', ''],
      default: '',
    },
    dateOfBirth: {
      type: Date,
    },
    bloodGroup: {
      type:    String,
      enum:    ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', ''],
      default: '',
    },
    address: {
      type:    addressSchema,
      default: () => ({}),
    },
    emergencyContact: {
      name:  { type: String, trim: true, default: '' },
      phone: { type: String, trim: true, default: '' },
    },
    medicalHistory: {
      type:    String,
      trim:    true,
      default: '',
      maxlength: 1000,
    },
    allergies: {
      type:    [String],
      default: [],
    },
  },
  { timestamps: true },
);

module.exports = mongoose.model('User', userSchema);

