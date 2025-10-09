const mongoose = require('mongoose');
const dotenv = require('dotenv');
const User = require('./models/User');
const connectDB = require('./config/db');

dotenv.config();

const fixExistingUsers = async () => {
  try {
    await connectDB();
    console.log('Connected to MongoDB');

    // Update all existing users to be approved
    const result = await User.updateMany(
      { 
        $or: [
          { isApproved: { $ne: true } },
          { isApproved: { $exists: false } }
        ]
      },
      { 
        $set: { 
          isApproved: true,
          isActive: true
        }
      }
    );

    console.log(`✅ Updated ${result.modifiedCount} users to be approved and active`);

    // Verify the fix
    const unapprovedUsers = await User.find({ isApproved: { $ne: true } });
    console.log(`📊 Remaining unapproved users: ${unapprovedUsers.length}`);

    const approvedUsers = await User.find({ isApproved: true });
    console.log(`✅ Total approved users: ${approvedUsers.length}`);

    // List all users for verification
    const allUsers = await User.find({}, 'firstName lastName email role isApproved isActive');
    console.log('\n👥 All Users Status:');
    allUsers.forEach(user => {
      const status = user.isApproved ? '✅' : '❌';
      const active = user.isActive ? '🟢' : '🔴';
      console.log(`${status}${active} ${user.firstName} ${user.lastName} (${user.email}) - ${user.role}`);
    });

    process.exit(0);
  } catch (error) {
    console.error('Error fixing users:', error);
    process.exit(1);
  }
};

console.log('🔧 Fixing existing users in database...');
fixExistingUsers();