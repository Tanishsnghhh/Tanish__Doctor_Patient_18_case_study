// ================================================================
//  backend/models/DoctorAvailability.js
//  Doctor Appointment Booking App — Doctor Availability Model
// ================================================================
//  Each document represents one day's availability for a doctor.
//  Multiple documents per doctor (one per active day of week).
// ================================================================

const mongoose = require('mongoose');

const availabilitySchema = new mongoose.Schema(
  {
    doctorId: {
      type:     mongoose.Schema.Types.ObjectId,
      ref:      'Doctor',
      required: [true, 'doctorId is required'],
      index:    true,
    },
    dayOfWeek: {
      type:     String,
      required: [true, 'Day of week is required'],
      enum:     ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    },
    startTime: {
      type:     String,         // "HH:MM" 24-hour format, e.g. "09:00"
      required: [true, 'Start time is required'],
      match:    [/^([01]\d|2[0-3]):([0-5]\d)$/, 'Use HH:MM format'],
    },
    endTime: {
      type:     String,
      required: [true, 'End time is required'],
      match:    [/^([01]\d|2[0-3]):([0-5]\d)$/, 'Use HH:MM format'],
    },
    slotDuration: {
      type:    Number,          // minutes per slot, e.g. 15 or 30
      default: 30,
      min:     5,
      max:     120,
    },
    availableSlots: {
      type:    [String],        // ["09:00","09:30","10:00", ...]
      default: [],
    },
  },
  { timestamps: true },
);

// Compound index: one availability record per doctor per day
availabilitySchema.index({ doctorId: 1, dayOfWeek: 1 }, { unique: true });

module.exports = mongoose.model('DoctorAvailability', availabilitySchema);
