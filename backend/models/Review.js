// ================================================================
//  backend/models/Review.js
//  Doctor Appointment Booking App — Review / Rating Model
// ================================================================
//  Each review links a patient → doctor with a 1-5 rating and
//  optional comment. The doctor's aggregate rating is updated
//  separately via a post-save hook or dedicated service.
// ================================================================

const mongoose = require('mongoose');

const reviewSchema = new mongoose.Schema(
  {
    doctorId: {
      type:     mongoose.Schema.Types.ObjectId,
      ref:      'Doctor',
      required: [true, 'doctorId is required'],
      index:    true,
    },
    patientId: {
      type:     mongoose.Schema.Types.ObjectId,
      ref:      'User',           // patients are stored in the User collection
      required: [true, 'patientId is required'],
      index:    true,
    },
    rating: {
      type:     Number,
      required: [true, 'Rating is required'],
      min:      [1, 'Rating must be at least 1'],
      max:      [5, 'Rating cannot exceed 5'],
    },
    comment: {
      type:    String,
      trim:    true,
      default: '',
      maxlength: 500,
    },
  },
  { timestamps: true },
);

// One review per patient per doctor
reviewSchema.index({ doctorId: 1, patientId: 1 }, { unique: true });

// ── Post-save: update doctor's average rating ────────────────────
reviewSchema.post('save', async function () {
  try {
    const Doctor = mongoose.model('Doctor');
    const stats = await mongoose.model('Review').aggregate([
      { $match: { doctorId: this.doctorId } },
      { $group: { _id: '$doctorId', avg: { $avg: '$rating' }, count: { $sum: 1 } } },
    ]);
    if (stats.length) {
      await Doctor.findByIdAndUpdate(this.doctorId, {
        rating:       Math.round(stats[0].avg * 10) / 10,
        totalReviews: stats[0].count,
      });
    }
  } catch (_) { /* silent — rating update is non-critical */ }
});

module.exports = mongoose.model('Review', reviewSchema);
