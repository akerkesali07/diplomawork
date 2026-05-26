require('dotenv').config();
const connectDB = require('./config/db');
const Category = require('./models/Category');
const Course = require('./models/Course');
const User = require('./models/User');
const Notification = require('./models/Notification');
const Progress = require('./models/Progress');
const Certificate = require('./models/Certificate');

// Material Icons codePoints used in Flutter for ref
const ICONS = {
  code: 0xe14f,
  palette: 0xe40a,
  business_center: 0xe0af,
  functions: 0xea75,
  translate: 0xe8e2,
  science: 0xea4b,
};

const categories = [
  { name: 'Бағдарламалау', iconCode: ICONS.code, color: '6C63FF', gradient1: '#6C63FF', gradient2: '#4ECDC4' },
  { name: 'Дизайн', iconCode: ICONS.palette, color: 'FF6B6B', gradient1: '#FF6B6B', gradient2: '#FFBE0B' },
  { name: 'Бизнес', iconCode: ICONS.business_center, color: '4ECDC4', gradient1: '#4ECDC4', gradient2: '#2EC4B6' },
  { name: 'Математика', iconCode: ICONS.functions, color: 'FFBE0B', gradient1: '#FFBE0B', gradient2: '#FF6B6B' },
  { name: 'Тілдер', iconCode: ICONS.translate, color: '667eea', gradient1: '#667eea', gradient2: '#764ba2' },
  { name: 'Ғылым', iconCode: ICONS.science, color: '4facfe', gradient1: '#4facfe', gradient2: '#00f2fe' },
];

const courses = [
  {
    title: 'Flutter — нөлден бастап әзірлеу',
    description: 'Flutter және Dart көмегімен мобильді қосымшаларды әзірлеудің толық курсы.',
    instructorName: 'Әсет Нұрланов',
    category: 'Бағдарламалау',
    rating: 4.9, reviewCount: 234, studentCount: 1204,
    totalDurationMinutes: 28 * 60,
    level: 'beginner', price: 29900, isFree: false, isFeatured: true,
    tags: ['Flutter', 'Dart', 'Mobile'],
    gradientStart: '#6C63FF', gradientEnd: '#4ECDC4', icon: '📱',
    lessons: [
      { title: 'Flutter-ке кіріспе', durationMinutes: 15, type: 'video', orderIndex: 0, content: 'Flutter — Google компаниясының бір кодтық базадан мобильді құрылғыларға, веб пен жұмыс үстеліне арналған UI-фреймворкі.' },
      { title: 'Орнату және баптау', durationMinutes: 20, type: 'article', orderIndex: 1, content: '# Flutter орнату\n\n## 1-қадам: Flutter SDK жүктеңіз\n## 2-қадам: Орта айнымалыларын баптаңыз\n## 3-қадам: flutter doctor іске қосыңыз' },
      { title: 'Dart негіздері', durationMinutes: 25, type: 'video', orderIndex: 2, content: 'Dart — Flutter-дің негізгі бағдарламалау тілі.' },
      {
        title: 'Тест: Flutter негіздері', durationMinutes: 10, type: 'quiz', orderIndex: 3, content: '',
        quiz: [
          { question: 'Flutter-ді кім әзірледі?', options: ['Apple', 'Google', 'Microsoft', 'Facebook'], correctIndex: 1, explanation: 'Flutter-ді Google әзірлеген.' },
          { question: 'Flutter қосымшалары қай тілде жазылады?', options: ['JavaScript', 'Kotlin', 'Dart', 'Swift'], correctIndex: 2, explanation: 'Flutter Dart тілін пайдаланады.' },
          { question: 'Hot Reload не істейді?', options: ['Құрылғыны қайта іске қосады', 'Кодтағы өзгерістерді бірден көрсетеді', 'Кэшті өшіреді', 'Қосымшаны компиляциялайды'], correctIndex: 1, explanation: 'Hot Reload бірден көрсетеді.' },
        ],
      },
      { title: 'Flutter виджеттері', durationMinutes: 30, type: 'video', orderIndex: 4, content: 'Flutter-дегі барлық нәрсе — виджет.' },
      { title: 'Тәжірибелік тапсырма', durationMinutes: 45, type: 'assignment', orderIndex: 5, content: 'Әдемі UI бар қарапайым санауыш қосымшасын жасаңыз.' },
    ],
  },
  {
    title: 'Бастаушыларға арналған UI/UX дизайн',
    description: 'Пайдаланушы интерфейсі мен тәжірибе дизайнының негіздері.',
    instructorName: 'Жанар Сейітқали',
    category: 'Дизайн',
    rating: 4.7, reviewCount: 189, studentCount: 876,
    totalDurationMinutes: 22 * 60,
    level: 'beginner', price: 24900, isFree: false, isFeatured: true,
    tags: ['Figma', 'UX', 'Design'],
    gradientStart: '#FF6B6B', gradientEnd: '#FFBE0B', icon: '🎨',
    lessons: [
      { title: 'UI/UX дегеніміз не', durationMinutes: 18, type: 'video', orderIndex: 0, content: 'UI — интерфейс, UX — пайдаланушы тәжірибесі.' },
      { title: 'Дизайн принциптері', durationMinutes: 22, type: 'article', orderIndex: 1, content: '# Дизайн принциптері\n\n1. Контраст\n2. Туралау\n3. Қайталау\n4. Жақындық' },
      { title: 'Figma-да жұмыс', durationMinutes: 35, type: 'video', orderIndex: 2, content: 'Figma — UI/UX дизайн үшін жетекші құрал.' },
      {
        title: 'Тест: Дизайн негіздері', durationMinutes: 10, type: 'quiz', orderIndex: 3, content: '',
        quiz: [
          { question: 'UX нені білдіреді?', options: ['User Experience', 'User Extension', 'Unique Experience', 'Universal Export'], correctIndex: 0, explanation: 'UX — User Experience.' },
          { question: 'UI дизайн үшін қандай құрал танымал?', options: ['Excel', 'Figma', 'Word', 'Notepad'], correctIndex: 1, explanation: 'Figma — ең танымал құрал.' },
        ],
      },
      { title: 'Макет жасау', durationMinutes: 40, type: 'assignment', orderIndex: 4, content: 'Figma-да мобильді қосымшаның макетін жасаңыз.' },
    ],
  },
  {
    title: 'Data Science үшін Python',
    description: 'Python көмегімен деректерді талдау және машиналық оқыту.',
    instructorName: 'Бауыржан Ахметов',
    category: 'Бағдарламалау',
    rating: 4.8, reviewCount: 312, studentCount: 1567,
    totalDurationMinutes: 40 * 60,
    level: 'intermediate', price: 39900, isFree: false, isFeatured: true,
    tags: ['Python', 'ML', 'Data'],
    gradientStart: '#4facfe', gradientEnd: '#00f2fe', icon: '🐍',
    lessons: [
      { title: 'Python-ға кіріспе', durationMinutes: 20, type: 'video', orderIndex: 0, content: 'Python — әмбебап бағдарламалау тілі.' },
      { title: 'Деректер түрлері мен айнымалылар', durationMinutes: 25, type: 'video', orderIndex: 1, content: 'Python-дағы негізгі деректер түрлері.' },
      { title: 'NumPy және Pandas', durationMinutes: 35, type: 'article', orderIndex: 2, content: '# NumPy және Pandas\n\nNumPy — массивтермен жұмыс істеу.\nPandas — деректерді талдау.' },
      {
        title: 'Тест: Python негіздері', durationMinutes: 10, type: 'quiz', orderIndex: 3, content: '',
        quiz: [
          { question: 'Python — бұл...', options: ['Компиляцияланатын тіл', 'Интерпретацияланатын тіл', 'Белгілеу тілі', 'Дерекқор'], correctIndex: 1, explanation: 'Python — интерпретацияланатын тіл.' },
          { question: 'Массивтермен жұмыс үшін қандай кітапхана?', options: ['React', 'NumPy', 'Flutter', 'Django'], correctIndex: 1, explanation: 'NumPy.' },
        ],
      },
      { title: 'Деректерді визуализациялау', durationMinutes: 30, type: 'video', orderIndex: 4, content: 'Matplotlib және Seaborn.' },
      { title: 'Жоба: Деректерді талдау', durationMinutes: 60, type: 'assignment', orderIndex: 5, content: 'Деректер жинағын талдап, визуализациялар жасаңыз.' },
    ],
  },
  {
    title: 'Бизнес негіздері',
    description: 'Қазақстанда өз бизнесіңізді қалай бастауға болады.',
    instructorName: 'Динара Қасымова',
    category: 'Бизнес',
    rating: 4.6, reviewCount: 145, studentCount: 543,
    totalDurationMinutes: 18 * 60,
    level: 'beginner', price: 19900, isFree: false, isFeatured: false,
    tags: ['Бизнес', 'Стартап'],
    gradientStart: '#4ECDC4', gradientEnd: '#2EC4B6', icon: '💼',
    lessons: [
      { title: 'Бизнеске кіріспе', durationMinutes: 20, type: 'video', orderIndex: 0, content: 'Қазақстандағы кәсіпкерлік негіздері.' },
      { title: 'Бизнес-жоспар', durationMinutes: 30, type: 'article', orderIndex: 1, content: '# Бизнес-жоспарды қалай құру керек\n\n## 1. Жоба түйіндемесі\n## 2. Нарықты талдау\n## 3. Қаржылық жоспар' },
      {
        title: 'Тест: Бизнес негіздері', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'Бизнес-жоспар дегеніміз не?', options: ['Жарнамалық буклет', 'Бизнес-стратегияны сипаттайтын құжат', 'Бухгалтерлік есеп', 'Заңды келісімшарт'], correctIndex: 1, explanation: 'Стратегияны сипаттайды.' },
        ],
      },
      { title: 'Тәжірибе: Сіздің бизнес-жоспарыңыз', durationMinutes: 45, type: 'assignment', orderIndex: 3, content: 'Қысқа бизнес-жоспар құрыңыз.' },
    ],
  },
  {
    title: 'IT мамандарына арналған ағылшын тілі',
    description: 'Әзірлеушілерге арналған техникалық ағылшын тілі.',
    instructorName: 'Айгерім Жақсыбекова',
    category: 'Тілдер',
    rating: 4.5, reviewCount: 98, studentCount: 432,
    totalDurationMinutes: 20 * 60,
    level: 'intermediate', price: 0, isFree: true, isFeatured: false,
    tags: ['Ағылшын', 'IT'],
    gradientStart: '#667eea', gradientEnd: '#764ba2', icon: '🇬🇧',
    lessons: [
      { title: 'IT Vocabulary basics', durationMinutes: 15, type: 'video', orderIndex: 0, content: 'Basic IT terms every developer should know.' },
      { title: 'Technical documentation', durationMinutes: 25, type: 'article', orderIndex: 1, content: '# Reading Technical Documentation' },
      {
        title: 'Тест: IT English', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'What does "API" stand for?', options: ['Application Program Interface', 'Applied Programming Instruction', 'Automatic Process Integration', 'Advanced Protocol Interface'], correctIndex: 0, explanation: 'API = Application Program Interface.' },
        ],
      },
      { title: 'Тапсырма: Write a README', durationMinutes: 30, type: 'assignment', orderIndex: 3, content: 'Write a README.md file in English.' },
    ],
  },
  {
    title: 'Алгебра және математикалық талдау',
    description: 'Техникалық мамандықтардың студенттеріне арналған жоғары математика.',
    instructorName: 'Марат Сейітжанов',
    category: 'Математика',
    rating: 4.4, reviewCount: 67, studentCount: 298,
    totalDurationMinutes: 35 * 60,
    level: 'advanced', price: 14900, isFree: false, isFeatured: false,
    tags: ['Математика', 'Талдау'],
    gradientStart: '#FFBE0B', gradientEnd: '#FF6B6B', icon: '📐',
    lessons: [
      { title: 'Жиындар мен функциялар', durationMinutes: 25, type: 'video', orderIndex: 0, content: 'Жиындар теориясы.' },
      { title: 'Шектер', durationMinutes: 30, type: 'article', orderIndex: 1, content: '# Функциялардың шектері' },
      {
        title: 'Тест: Шектер', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'n→∞ кезінде 1/n шегі неге тең?', options: ['1', '∞', '0', 'Жоқ'], correctIndex: 2, explanation: '1/n → 0.' },
        ],
      },
      { title: 'Туындылар', durationMinutes: 35, type: 'video', orderIndex: 3, content: 'Туынды ұғымы.' },
    ],
  },
  {
    title: 'React Native мобильді қосымшалар',
    description: 'React Native көмегімен кроссплатформалық әзірлеу.',
    instructorName: 'Әсет Нұрланов',
    category: 'Бағдарламалау',
    rating: 4.7, reviewCount: 156, studentCount: 789,
    totalDurationMinutes: 26 * 60,
    level: 'intermediate', price: 34900, isFree: false, isFeatured: false,
    tags: ['React Native', 'JavaScript'],
    gradientStart: '#f093fb', gradientEnd: '#f5576c', icon: '⚛️',
    lessons: [
      { title: 'React Native-ке кіріспе', durationMinutes: 20, type: 'video', orderIndex: 0, content: 'React Native — мобильді қосымшалар жасау фреймворкі.' },
      { title: 'JSX және компоненттер', durationMinutes: 25, type: 'article', orderIndex: 1, content: '# JSX және компоненттер' },
      {
        title: 'Тест: React Native', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'React Native қай тілге негізделген?', options: ['Dart', 'Python', 'JavaScript', 'Swift'], correctIndex: 2, explanation: 'JavaScript.' },
        ],
      },
      { title: 'Навигация және күй', durationMinutes: 30, type: 'video', orderIndex: 3, content: 'React Navigation.' },
    ],
  },
  {
    title: 'Физика негіздері',
    description: 'Механика, термодинамика, электродинамика.',
    instructorName: 'Нұрлан Бекенов',
    category: 'Ғылым',
    rating: 4.3, reviewCount: 45, studentCount: 187,
    totalDurationMinutes: 30 * 60,
    level: 'beginner', price: 0, isFree: true, isFeatured: false,
    tags: ['Физика', 'Ғылым'],
    gradientStart: '#4facfe', gradientEnd: '#00f2fe', icon: '⚗️',
    lessons: [
      { title: 'Механика: Ньютон заңдары', durationMinutes: 25, type: 'video', orderIndex: 0, content: 'Ньютонның үш заңы.' },
      { title: 'Кинематика', durationMinutes: 20, type: 'article', orderIndex: 1, content: '# Кинематика\n\nS = v·t\nS = v₀t + at²/2' },
      {
        title: 'Тест: Механика', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'Ньютонның қанша заңы бар?', options: ['1', '2', '3', '4'], correctIndex: 2, explanation: 'Үш заң.' },
          { question: 'Еркін құлау үдеуі ≈', options: ['5 м/с²', '9.8 м/с²', '15 м/с²', '100 м/с²'], correctIndex: 1, explanation: 'g ≈ 9.8 м/с².' },
        ],
      },
    ],
  },
  {
    title: 'Дизайнерлерге арналған Photoshop',
    description: 'Adobe Photoshop-та кәсіби жұмыс.',
    instructorName: 'Жанар Сейітқали',
    category: 'Дизайн',
    rating: 4.6, reviewCount: 112, studentCount: 654,
    totalDurationMinutes: 24 * 60,
    level: 'intermediate', price: 22900, isFree: false, isFeatured: false,
    tags: ['Photoshop', 'Дизайн'],
    gradientStart: '#f093fb', gradientEnd: '#f5576c', icon: '🖼️',
    lessons: [
      { title: 'Photoshop интерфейсі', durationMinutes: 20, type: 'video', orderIndex: 0, content: 'Photoshop құралдарына шолу.' },
      { title: 'Қабаттармен жұмыс', durationMinutes: 25, type: 'article', orderIndex: 1, content: '# Photoshop-тағы қабаттар' },
      {
        title: 'Тест: Photoshop', durationMinutes: 10, type: 'quiz', orderIndex: 2, content: '',
        quiz: [
          { question: 'Қандай формат қабаттарды сақтайды?', options: ['JPEG', 'PNG', 'PSD', 'GIF'], correctIndex: 2, explanation: 'PSD.' },
        ],
      },
    ],
  },
];

async function seed() {
  await connectDB();
  console.log('Clearing collections...');
  await Promise.all([
    Category.deleteMany({}),
    Course.deleteMany({}),
    Notification.deleteMany({}),
    Progress.deleteMany({}),
    Certificate.deleteMany({}),
  ]);

  console.log('Inserting categories...');
  await Category.insertMany(categories);

  console.log('Inserting courses...');
  await Course.insertMany(courses);

  console.log('Creating demo admin user...');
  const adminEmail = 'admin@eduspace.kz';
  let admin = await User.findOne({ email: adminEmail });
  if (!admin) {
    admin = await User.create({
      name: 'Әкімші',
      email: adminEmail,
      password: 'admin123',
      role: 'admin',
    });
    console.log('  → admin@eduspace.kz / admin123');
  }

  const demoEmail = 'aliya@example.com';
  let demo = await User.findOne({ email: demoEmail });
  if (!demo) {
    demo = await User.create({
      name: 'Әлия Бекова',
      email: demoEmail,
      password: 'demo123',
      role: 'student',
      totalPoints: 4850,
      streak: 12,
    });
    console.log('  → aliya@example.com / demo123');
  }

  console.log('Enrolling demo user in courses...');
  const allCourses = await Course.find({});
  // Enroll in first 5 courses
  const enrolled = allCourses.slice(0, 5);
  demo.enrolledCourseIds = enrolled.map((c) => c._id);
  // Mark first 2 as completed
  demo.completedCourseIds = enrolled.slice(0, 2).map((c) => c._id);
  // Bookmark courses 6 and 7 (not enrolled)
  demo.bookmarkedCourseIds = allCourses.slice(5, 7).map((c) => c._id);
  await demo.save();

  console.log('Seeding progress for demo user...');
  for (let i = 0; i < enrolled.length; i++) {
    const course = enrolled[i];
    const lessonIds = course.lessons.map((l) => l._id);
    let completed;
    if (i < 2) {
      // Completed: all lessons done
      completed = lessonIds;
    } else if (i === 2) {
      // 33% progress
      completed = lessonIds.slice(0, Math.max(1, Math.floor(lessonIds.length * 0.33)));
    } else if (i === 3) {
      // 25% progress
      completed = lessonIds.slice(0, Math.max(1, Math.floor(lessonIds.length * 0.25)));
    } else {
      // 20% progress
      completed = lessonIds.slice(0, Math.max(1, Math.floor(lessonIds.length * 0.2)));
    }
    await Progress.create({
      userId: demo._id,
      courseId: course._id,
      completedLessonIds: completed,
      lastAccessed: new Date(),
    });
  }

  console.log('Issuing certificates for completed courses...');
  const completedCourses = enrolled.slice(0, 2);
  for (let i = 0; i < completedCourses.length; i++) {
    const c = completedCourses[i];
    await Certificate.create({
      userId: demo._id,
      courseId: c._id,
      courseTitle: c.title,
      userName: demo.name,
      certificateNumber: `EDU-2026-${String(i + 1).padStart(4, '0')}`,
      grade: 90 + i * 5,
    });
  }

  console.log('Seeding demo notifications...');
  await Notification.insertMany([
    {
      userId: demo._id,
      title: 'Жаңа сабақ қолжетімді',
      message: '"Flutter әзірлеу" курсына навигация туралы жаңа сабақ қосылды.',
      type: 'courseUpdate',
    },
    {
      userId: demo._id,
      title: 'Жетістік ашылды!',
      message: 'Жоғары балл үшін "Үздік оқушы" жетістігіне ие болдыңыз.',
      type: 'achievement',
    },
    {
      userId: demo._id,
      title: 'Оқу туралы еске салу',
      message: '"Бастаушыларға арналған Dart" курсын бүгін жалғастыруды ұмытпаңыз.',
      type: 'reminder',
      isRead: true,
    },
  ]);

  console.log('Done.');
  process.exit(0);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
