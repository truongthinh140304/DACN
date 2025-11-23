require('dotenv').config();
const { connectDB, sequelize } = require('../config/db');
const { Parent, Child, Schedule, Task, PointsHistory, Emotion } = require('../models');

const seedDatabase = async () => {
  try {
    await connectDB();
    await sequelize.sync({ force: false });

    console.log('🌱 Starting database seeding...');

    // Create Parents
    const parent1 = await Parent.create({
      name: 'Nguyễn Văn A',
      email: 'parent1@example.com',
      password: 'password123'
    });

    const parent2 = await Parent.create({
      name: 'Trần Thị B',
      email: 'parent2@example.com',
      password: 'password123'
    });

    console.log('✅ Created parents');

    // Create Children
    const child1 = await Child.create({
      parent_id: parent1.id,
      name: 'Nguyễn Văn An',
      age: 8
    });

    const child2 = await Child.create({
      parent_id: parent1.id,
      name: 'Nguyễn Thị Lan',
      age: 6
    });

    const child3 = await Child.create({
      parent_id: parent2.id,
      name: 'Trần Văn Minh',
      age: 10
    });

    console.log('✅ Created children');

    // Create Schedules
    const today = new Date().toISOString().split('T')[0];
    
    await Schedule.bulkCreate([
      {
        child_id: child1.id,
        type: 'study',
        start_time: '08:00:00',
        end_time: '09:30:00',
        date: today
      },
      {
        child_id: child1.id,
        type: 'play',
        start_time: '10:00:00',
        end_time: '11:00:00',
        date: today
      },
      {
        child_id: child1.id,
        type: 'meal',
        start_time: '12:00:00',
        end_time: '12:30:00',
        date: today
      },
      {
        child_id: child1.id,
        type: 'study',
        start_time: '14:00:00',
        end_time: '15:30:00',
        date: today
      },
      {
        child_id: child1.id,
        type: 'sleep',
        start_time: '21:00:00',
        end_time: '07:00:00',
        date: today
      },
      {
        child_id: child2.id,
        type: 'study',
        start_time: '09:00:00',
        end_time: '10:00:00',
        date: today
      },
      {
        child_id: child2.id,
        type: 'play',
        start_time: '15:00:00',
        end_time: '16:30:00',
        date: today
      }
    ]);

    console.log('✅ Created schedules');

    // Create Tasks
    await Task.bulkCreate([
      {
        child_id: child1.id,
        title: 'Làm bài tập Toán',
        description: 'Hoàn thành 10 bài tập trong sách',
        reward: 50,
        status: 'pending'
      },
      {
        child_id: child1.id,
        title: 'Đọc sách 30 phút',
        description: 'Đọc chương 1-2 của cuốn sách yêu thích',
        reward: 30,
        status: 'completed'
      },
      {
        child_id: child1.id,
        title: 'Dọn dẹp phòng',
        description: 'Sắp xếp đồ chơi và quần áo gọn gàng',
        reward: 40,
        status: 'pending'
      },
      {
        child_id: child2.id,
        title: 'Vẽ tranh',
        description: 'Vẽ một bức tranh về gia đình',
        reward: 35,
        status: 'pending'
      },
      {
        child_id: child2.id,
        title: 'Học từ vựng tiếng Anh',
        description: 'Học 10 từ mới',
        reward: 25,
        status: 'completed'
      }
    ]);

    console.log('✅ Created tasks');

    // Create Points History
    await PointsHistory.bulkCreate([
      {
        child_id: child1.id,
        points: 30,
        note: 'Completed task: Đọc sách 30 phút'
      },
      {
        child_id: child1.id,
        points: 20,
        note: 'Bonus: Ngoan ngoãn cả ngày'
      },
      {
        child_id: child2.id,
        points: 25,
        note: 'Completed task: Học từ vựng tiếng Anh'
      },
      {
        child_id: child1.id,
        points: -50,
        note: 'Đổi thưởng: Đồ chơi mới'
      }
    ]);

    console.log('✅ Created points history');

    // Create Emotions
    await Emotion.bulkCreate([
      {
        child_id: child1.id,
        mood: 'happy',
        date: today,
        note: 'Rất vui vì được đi chơi công viên'
      },
      {
        child_id: child1.id,
        mood: 'excited',
        date: new Date(Date.now() - 86400000).toISOString().split('T')[0],
        note: 'Hào hứng với bài học mới'
      },
      {
        child_id: child2.id,
        mood: 'happy',
        date: today,
        note: 'Vui vẻ cả ngày'
      },
      {
        child_id: child2.id,
        mood: 'calm',
        date: new Date(Date.now() - 86400000).toISOString().split('T')[0],
        note: 'Bình tĩnh và tập trung'
      }
    ]);

    console.log('✅ Created emotions');

    console.log('\n🎉 Database seeding completed successfully!');
    console.log('\n📝 Test accounts:');
    console.log('   Parent 1: parent1@example.com / password123');
    console.log('   Parent 2: parent2@example.com / password123');
    console.log('\n✅ You can now start the server with: npm start');

    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding database:', error);
    process.exit(1);
  }
};

seedDatabase();

