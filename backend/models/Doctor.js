// ================================================================
//  backend/models/Doctor.js
//  Doctor Appointment Booking App — Doctor Mongoose Model
// ================================================================
//  Production-style schema with full validation, indexing,
//  bcrypt password hashing middleware, and all required fields.
// ================================================================

const mongoose = require('mongoose');
const bcrypt   = require('bcryptjs');

const clinicAddressSchema = new mongoose.Schema(
  {
    street:  { type: String, trim: true, default: '' },
    city:    { type: String, trim: true, default: '' },
    state:   { type: String, trim: true, default: '' },
    country: { type: String, trim: true, default: 'India' },
    pincode: { type: String, trim: true, default: '' },
  },
  { _id: false },
);

const doctorSchema = new mongoose.Schema(
  {
    // ── Identity ──────────────────────────────────────────────
    fullName: {
      type:      String,
      required:  [true, 'Full name is required'],
      trim:      true,
      minlength: 2,
      maxlength: 100,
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
    password: {
      type:     String,
      required: [true, 'Password is required'],
      minlength: 6,
      select:   false,           // never returned in queries by default
    },
    phoneNumber: {
      type:     String,
      required: [true, 'Phone number is required'],
      trim:     true,
      match:    [/^\+?[0-9]{7,15}$/, 'Please enter a valid phone number'],
    },
    gender: {
      type: String,
      enum: ['Male', 'Female', 'Other'],
    },
    profilePhoto: {
      type:    String,           // URL to stored image
      default: '',
    },
    dateOfBirth: {
      type: Date,
    },

    // ── Medical credentials ───────────────────────────────────
    medicalLicenseNumber: {
      type:     String,
      required: [true, 'Medical license number is required'],
      unique:   true,
      trim:     true,
      index:    true,
    },
    specialization: {
      type:     String,
      required: [true, 'Specialization is required'],
      trim:     true,
      enum: [
        'Cardiologist',
        'Dermatologist',
        'Neurologist',
        'Orthopedic',
        'General Physician',
        'Pediatrics',
        'Gynecology',
        'Ophthalmology',
        'Psychiatry',
        'ENT (Ear, Nose & Throat)',
        'Other',
      ],
    },
    experienceYears: {
      type:    Number,
      min:     0,
      max:     60,
      default: 0,
    },
    hospitalAffiliation: {
      type:    String,
      trim:    true,
      default: '',
    },
    clinicAddress: {
      type:    clinicAddressSchema,
      default: () => ({}),
    },
    consultationFee: {
      type:    Number,
      min:     0,
      default: 0,
    },
    languagesSpoken: {
      type:    [String],
      default: ['English'],
    },
    bio: {
      type:    String,
      trim:    true,
      default: '',
      maxlength: 1000,
    },

    // ── Stats ─────────────────────────────────────────────────
    rating: {
      type:    Number,
      default: 0,
      min:     0,
      max:     5,
    },
    totalReviews: {
      type:    Number,
      default: 0,
    },

    // ── Status ────────────────────────────────────────────────
    verificationStatus: {
      type:    String,
      enum:    ['pending', 'approved', 'rejected'],
      default: 'pending',
    },
    isActive: {
      type:    Boolean,
      default: true,
    },
  },
  { timestamps: true },
);

// ── Indexes ───────────────────────────────────────────────────────
// (email and medicalLicenseNumber already indexed via schema field `index: true`)
doctorSchema.index({ specialization: 1 });
doctorSchema.index({ verificationStatus: 1, isActive: 1 });

// ── Pre-save middleware: hash password ────────────────────────────
doctorSchema.pre('save', async function () {
  // Only hash if password field was modified (or is new)
  if (!this.isModified('password')) return;
  this.password = await bcrypt.hash(this.password, 10);
});

// ── Instance method: compare password ────────────────────────────
doctorSchema.methods.comparePassword = async function (candidate) {
  return bcrypt.compare(candidate, this.password);
};

module.exports = mongoose.model('Doctor', doctorSchema);
