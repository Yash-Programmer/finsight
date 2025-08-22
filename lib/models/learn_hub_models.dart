import 'package:flutter/material.dart';

/// Represents the three skill levels in the Learn Hub
enum SkillLevel {
  basic(
    title: 'Basic',
    description: 'Foundations of Finance',
    subtitle: 'For beginners and school/college students',
    color: Colors.lightBlue,
    icon: Icons.school,
  ),
  intermediate(
    title: 'Intermediate',
    description: 'Confident Finance User',
    subtitle: 'For college students and early jobbers',
    color: Colors.amber,
    icon: Icons.trending_up,
  ),
  advanced(
    title: 'Advanced',
    description: 'Financial Pro Toolkit',
    subtitle: 'For working professionals',
    color: Colors.red,
    icon: Icons.business_center,
  );

  const SkillLevel({
    required this.title,
    required this.description,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String title;
  final String description;
  final String subtitle;
  final Color color;
  final IconData icon;
}

/// Represents different content block types for engaging learning
enum ContentBlockType {
  intro,
  visual,
  infographic,
  flashcard,
  caseStudy,
  quiz,
  tip,
  example,
  calculator,
  simulation,
}

/// A content block within a learning topic
class ContentBlock {
  final String id;
  final ContentBlockType type;
  final String title;
  final String content;
  final Map<String, dynamic>? data; // For interactive content
  final String? imageUrl;
  final List<String>? keyPoints;
  final Map<String, String>? examples;

  ContentBlock({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.data,
    this.imageUrl,
    this.keyPoints,
    this.examples,
  });

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return ContentBlock(
      id: json['id'],
      type: ContentBlockType.values[json['type']],
      title: json['title'],
      content: json['content'],
      data: json['data'],
      imageUrl: json['imageUrl'],
      keyPoints: json['keyPoints']?.cast<String>(),
      examples: json['examples']?.cast<String, String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'title': title,
      'content': content,
      'data': data,
      'imageUrl': imageUrl,
      'keyPoints': keyPoints,
      'examples': examples,
    };
  }
}

/// A quiz question with instant feedback
class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;
  final String? funComment; // For gamified feel

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.funComment,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'],
      question: json['question'],
      options: json['options'].cast<String>(),
      correctAnswer: json['correctAnswer'],
      explanation: json['explanation'],
      funComment: json['funComment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'funComment': funComment,
    };
  }
}

/// Represents a complete learning topic
class LearningTopic {
  final String id;
  final String title;
  final String description;
  final SkillLevel level;
  final IconData icon;
  final String estimatedTime;
  final List<String> tags;
  final List<ContentBlock> contentBlocks;
  final List<QuizQuestion> quiz;
  final String? nextTopicId;
  final bool isUnlocked;
  final double progressPercentage;
  final int? userScore;
  final DateTime? completedAt;

  LearningTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.icon,
    required this.estimatedTime,
    required this.tags,
    required this.contentBlocks,
    required this.quiz,
    this.nextTopicId,
    this.isUnlocked = true,
    this.progressPercentage = 0.0,
    this.userScore,
    this.completedAt,
  });

  bool get isCompleted => progressPercentage >= 100.0;
  bool get hasStarted => progressPercentage > 0.0;

  LearningTopic copyWith({
    String? id,
    String? title,
    String? description,
    SkillLevel? level,
    IconData? icon,
    String? estimatedTime,
    List<String>? tags,
    List<ContentBlock>? contentBlocks,
    List<QuizQuestion>? quiz,
    String? nextTopicId,
    bool? isUnlocked,
    double? progressPercentage,
    int? userScore,
    DateTime? completedAt,
  }) {
    return LearningTopic(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      level: level ?? this.level,
      icon: icon ?? this.icon,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      tags: tags ?? this.tags,
      contentBlocks: contentBlocks ?? this.contentBlocks,
      quiz: quiz ?? this.quiz,
      nextTopicId: nextTopicId ?? this.nextTopicId,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      userScore: userScore ?? this.userScore,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

/// User's overall progress and achievements
class UserProgress {
  final Map<String, double> topicProgress;
  final Map<String, int> topicScores;
  final Map<String, DateTime> completionDates;
  final int totalXP;
  final List<String> achievements;
  final int streakDays;
  final DateTime? lastActivityDate;

  UserProgress({
    this.topicProgress = const {},
    this.topicScores = const {},
    this.completionDates = const {},
    this.totalXP = 0,
    this.achievements = const [],
    this.streakDays = 0,
    this.lastActivityDate,
  });

  double getOverallProgress(SkillLevel level, List<LearningTopic> topics) {
    final levelTopics = topics.where((t) => t.level == level).toList();
    if (levelTopics.isEmpty) return 0.0;

    double totalProgress = 0.0;
    for (final topic in levelTopics) {
      totalProgress += topicProgress[topic.id] ?? 0.0;
    }
    return totalProgress / levelTopics.length;
  }

  int getCompletedTopicsCount(SkillLevel level, List<LearningTopic> topics) {
    return topics
        .where((t) => t.level == level && (topicProgress[t.id] ?? 0.0) >= 100.0)
        .length;
  }

  UserProgress copyWith({
    Map<String, double>? topicProgress,
    Map<String, int>? topicScores,
    Map<String, DateTime>? completionDates,
    int? totalXP,
    List<String>? achievements,
    int? streakDays,
    DateTime? lastActivityDate,
  }) {
    return UserProgress(
      topicProgress: topicProgress ?? this.topicProgress,
      topicScores: topicScores ?? this.topicScores,
      completionDates: completionDates ?? this.completionDates,
      totalXP: totalXP ?? this.totalXP,
      achievements: achievements ?? this.achievements,
      streakDays: streakDays ?? this.streakDays,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
    );
  }
}

/// Static data for all learning topics
class LearnHubData {
  static List<LearningTopic> getAllTopics() {
    return [
      ...getBasicTopics(),
      ...getIntermediateTopics(),
      ...getAdvancedTopics(),
    ];
  }

  static List<LearningTopic> getBasicTopics() {
    return [
      LearningTopic(
        id: 'basic_what_is_money',
        title: 'What is Money?',
        description:
            'Understanding the basics of money and its functions in everyday life',
        level: SkillLevel.basic,
        icon: Icons.account_balance_wallet,
        estimatedTime: '12 min',
        tags: ['Basics', 'Foundation'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_money',
            type: ContentBlockType.intro,
            title: 'The Story of Money',
            content:
                'Imagine a world without money! How would you buy your favorite snacks? How would shopkeepers know the value of different things? Money is one of humanity\'s greatest inventions. It makes our lives easier by helping us trade, save, and measure value. From the barter system thousands of years ago to today\'s digital payments, money has evolved but its core purpose remains the same - to make transactions smooth and fair.',
          ),
          ContentBlock(
            id: 'visual_money_evolution',
            type: ContentBlockType.visual,
            title: 'Evolution of Money Through Time',
            content: 'Money has taken many forms throughout history',
            keyPoints: [
              'Ancient Times: Cowrie shells, grain, cattle as currency',
              'Metal Era: Gold, silver, copper coins for durability',
              'Paper Money: Lighter, easier to carry than heavy metals',
              'Digital Age: Cards, UPI, cryptocurrencies for convenience',
              'Future: Contactless, biometric, and AI-powered payments',
            ],
          ),
          ContentBlock(
            id: 'visual_money_functions',
            type: ContentBlockType.visual,
            title: 'The Three Superpowers of Money',
            content:
                'Every piece of money has three magical abilities that make our economy work',
            keyPoints: [
              'Medium of Exchange: Instead of trading 10 apples for 1 book, we use money as the middleman',
              'Store of Value: You can save money today and it will still have value next month or next year',
              'Unit of Account: Money gives us a common way to compare values - we know ₹500 is more than ₹100',
            ],
          ),
          ContentBlock(
            id: 'example_indian_currency',
            type: ContentBlockType.example,
            title: 'Indian Rupee: Our National Currency',
            content:
                'The Indian Rupee (₹) is not just money - it\'s a symbol of our nation\'s economic strength. Each note and coin tells a story of India\'s heritage, from Mahatma Gandhi on notes to our national emblem on coins.',
            examples: {
              'Coins (₹1-₹20)':
                  'Perfect for bus fare, tea, auto-rickshaw rides, small temple donations',
              'Small Notes (₹10-₹100)':
                  'Great for meals, groceries, medicines, local market shopping',
              'Large Notes (₹200-₹2000)':
                  'Used for electronics, clothes, restaurant bills, fuel',
            },
          ),
          ContentBlock(
            id: 'flashcard_money_facts',
            type: ContentBlockType.flashcard,
            title: 'Fun Money Facts About India',
            content: 'Did you know these amazing facts about Indian money?',
            keyPoints: [
              'India was the first country to use cotton for making paper money',
              'The ₹ symbol was designed by an Indian and adopted in 2010',
              'Indian banknotes have 17 languages printed on them',
              'The largest denomination ever was ₹10,000 note (discontinued in 1978)',
              'RBI prints around 2-3 billion notes every year',
            ],
          ),
          ContentBlock(
            id: 'tip_money_wisdom',
            type: ContentBlockType.tip,
            title: 'Golden Rules for Young Money Managers',
            content: 'Start building good money habits early in life',
            keyPoints: [
              'Count your money regularly - know what you have',
              'Keep some money safe in a piggy bank or savings account',
              'Think before you spend - ask "Do I really need this?"',
              'Learn to differentiate between wants and needs',
              'Never borrow money for things you want but don\'t need',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'money_q1',
            question: 'What are the three main functions of money?',
            options: [
              'Medium of exchange, store of value, unit of account',
              'Buying, selling, saving',
              'Cash, digital, credit cards',
            ],
            correctAnswer: 0,
            explanation:
                'Money serves as a medium of exchange, store of value, and unit of account.',
            funComment: 'Money genius! You understand the basics perfectly! 💰',
          ),
          QuizQuestion(
            id: 'money_q2',
            question: 'Which shows money as a "store of value"?',
            options: [
              'Buying a book with ₹200',
              'Saving ₹1000 for future use',
              'Comparing mobile phone prices',
            ],
            correctAnswer: 1,
            explanation:
                'Saving money for future use demonstrates its store of value function.',
            funComment: 'Smart saver! You\'re building great money habits! 🐷',
          ),
          QuizQuestion(
            id: 'money_q3',
            question: 'Which body issues currency notes in India?',
            options: [
              'Ministry of Finance',
              'Reserve Bank of India (RBI)',
              'State Bank of India',
            ],
            correctAnswer: 1,
            explanation:
                'The Reserve Bank of India issues banknotes while the Government of India mints coins.',
            funComment: 'RBI ranger! You know who prints the money! 🏦',
          ),
          QuizQuestion(
            id: 'money_q4',
            question: '₹ symbol was officially adopted in which year?',
            options: ['2005', '2010', '2015'],
            correctAnswer: 1,
            explanation: 'The Indian Rupee symbol (₹) was adopted in 2010.',
            funComment: 'Currency historian! You know your symbols! ✨',
          ),
          QuizQuestion(
            id: 'money_q5',
            question: 'Which is NOT a characteristic of good money?',
            options: [
              'Durability',
              'Portability',
              'Must always increase in value every year',
            ],
            correctAnswer: 2,
            explanation:
                'Good money is durable, portable, divisible, and stable—but it is not required to always appreciate.',
            funComment: 'Money logic master! Great critical thinking! 🧠',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_saving_vs_spending',
        title: 'Saving vs Spending',
        description:
            'Learn the art of balancing your money between today and tomorrow',
        level: SkillLevel.basic,
        icon: Icons.savings,
        estimatedTime: '15 min',
        tags: ['Saving', 'Budgeting', 'Essential'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_saving_spending',
            type: ContentBlockType.intro,
            title: 'The Money Balance Game',
            content:
                'Every rupee that comes into your hands faces a choice: Should it be spent today or saved for tomorrow? This is the fundamental decision that shapes your financial future. Learning to balance saving and spending is like learning to walk - it takes practice, but once you master it, it becomes natural. The key is understanding that both saving and spending have their place in a healthy financial life.',
          ),
          ContentBlock(
            id: 'visual_saving_benefits',
            type: ContentBlockType.visual,
            title: 'Why Saving is Your Superpower',
            content:
                'Saving money gives you incredible powers that spending immediately cannot',
            keyPoints: [
              'Emergency Shield: Handle unexpected expenses like medical bills or bike repairs',
              'Dream Achiever: Buy that laptop, bike, or pay for a special course you want',
              'Freedom Creator: Have choices instead of being forced into decisions',
              'Stress Reducer: Sleep peacefully knowing you have money backup',
              'Opportunity Grabber: Take advantage of great deals when they appear',
            ],
          ),
          ContentBlock(
            id: 'flashcard_saving_strategies',
            type: ContentBlockType.flashcard,
            title: 'Smart Saving Strategies for Students',
            content: 'Proven methods to save money without feeling restricted',
            keyPoints: [
              'Pay Yourself First: Save before spending on anything else',
              '24-Hour Rule: Wait a day before buying non-essential items',
              'Find Free Fun: Explore parks, libraries, free events instead of costly entertainment',
              'Track Every Rupee: Know where your money goes each day',
              'Goal-Based Saving: Save for specific things, not just "someday"',
              'Challenge Friends: Make saving a fun competition with friends',
            ],
          ),
          ContentBlock(
            id: 'case_study_rahul_phone',
            type: ContentBlockType.caseStudy,
            title: 'Rahul\'s Smart Phone Strategy',
            content:
                'Rahul, a 19-year-old college student, desperately wanted the latest smartphone worth ₹50,000. His part-time job gave him ₹2,000 per month. Instead of taking a loan with 18% interest, Rahul made a plan: \n\n• Saved ₹1,200 monthly (60% of income)\n• Used ₹800 for personal expenses\n• Found a second income source (tutoring) for ₹800/month\n• Bought the phone after 10 months\n• Saved ₹9,000 in interest charges\n• Felt proud of his achievement\n\nThe best part? By the time he bought it, an even better model was available at the same price!',
          ),
          ContentBlock(
            id: 'tip_spending_wisdom',
            type: ContentBlockType.tip,
            title: 'Smart Spending Rules',
            content: 'Guidelines to spend money wisely',
            keyPoints: [
              'Needs vs Wants: Always satisfy needs first, wants second',
              'Compare final prices: Look at MRP including GST, not just base price',
              'Quality over quantity: Sometimes paying more upfront saves money long-term',
              'Avoid emotional shopping: Don\'t shop when stressed, sad, or celebrating',
              'Use price comparison apps: Websites like PriceDekho, MySmartPrice for electronics',
              'Seasonal shopping: Buy clothes in off-season, electronics during sale periods',
              'Local vs online: Factor in delivery charges, return policies, warranty support',
            ],
          ),
          ContentBlock(
            id: 'calculator_saving_goal',
            type: ContentBlockType.calculator,
            title: 'Saving Goal Calculator',
            content: 'Calculate how long it takes to reach your saving goals',
            data: {
              'type': 'saving_calculator',
              'fields': ['target_amount', 'monthly_saving'],
              'formula': 'months_to_goal',
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'saving_q1',
            question: 'What is the "pay yourself first" principle?',
            options: [
              'Pay all bills before saving',
              'Save money before spending on wants',
              'Always buy the cheapest option',
            ],
            correctAnswer: 1,
            explanation:
                'Pay yourself first means saving a portion of your income before spending on non-essential items.',
            funComment: 'Saving superstar! You understand priorities! 🌟',
          ),
          QuizQuestion(
            id: 'saving_q2',
            question: 'Why is the 24-hour rule helpful?',
            options: [
              'It helps avoid impulse purchases',
              'It makes things cheaper',
              'It\'s required by law',
            ],
            correctAnswer: 0,
            explanation:
                'Waiting 24 hours helps you think clearly about whether you really need to buy something.',
            funComment: 'Wise shopper! You\'re developing great habits! 🛡️',
          ),
          QuizQuestion(
            id: 'saving_q3',
            question:
                'If you save ₹1,000 every month at 6% annual interest, roughly how much will you have after 1 year (ignoring compounding precision)?',
            options: ['₹12,000', '₹12,600', '₹18,000'],
            correctAnswer: 1,
            explanation:
                '₹1,000 × 12 = ₹12,000 plus about 6% interest ≈ ₹720 → ~₹12,600 (approx).',
            funComment: 'Numbers ninja! You estimated smartly! 🔢',
          ),
          QuizQuestion(
            id: 'saving_q4',
            question:
                'Which instrument is BEST for building a short-term (6 month) emergency fund?',
            options: [
              'Equity mutual fund',
              'Savings account / liquid fund',
              'Gold jewellery',
            ],
            correctAnswer: 1,
            explanation:
                'Emergency funds need safety and liquidity—savings account or liquid fund works best.',
            funComment: 'Safety strategist! You chose liquidity! 💧',
          ),
          QuizQuestion(
            id: 'saving_q5',
            question:
                'What is a realistic beginner monthly savings target if pocket money is ₹5,000?',
            options: ['₹500 (10%)', '₹4,000 (80%)', '₹0 (skip saving)'],
            correctAnswer: 0,
            explanation:
                'Starting with 10% (₹500) is realistic and helps build the habit without feeling deprived.',
            funComment: 'Habit builder! Small consistent steps win! 🪜',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_digital_payments',
        title: 'Digital Payments',
        description:
            'Master UPI, wallets, and digital money safely in the Digital India era',
        level: SkillLevel.basic,
        icon: Icons.qr_code_scanner,
        estimatedTime: '18 min',
        tags: ['Digital', 'UPI', 'Modern'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_digital_india',
            type: ContentBlockType.intro,
            title: 'Digital India Payment Revolution',
            content:
                'Welcome to the future of money! India has become the global leader in digital payments, processing more digital transactions than any other country. What started as a way to make payments easier has transformed into a cashless ecosystem that\'s changing how we live, work, and do business. From paying for street food to booking movie tickets, digital payments have made our lives incredibly convenient and secure.',
          ),
          ContentBlock(
            id: 'visual_upi_ecosystem',
            type: ContentBlockType.visual,
            title: 'Understanding the UPI Magic',
            content:
                'UPI (Unified Payments Interface) is India\'s revolutionary payment system',
            keyPoints: [
              'UPI ID: Your unique payment address like yourname@paytm (no need to share bank details)',
              'QR Codes: Scan and pay instantly at any shop, from vegetable vendors to malls',
              'Bank Integration: Directly connected to your bank account - no wallet loading needed',
              'Multiple Apps: Use any UPI app (PayTM, PhonePe, GPay) with any bank account',
              '24/7 Availability: Send money anytime, anywhere, even on holidays',
            ],
          ),
          ContentBlock(
            id: 'flashcard_digital_types',
            type: ContentBlockType.flashcard,
            title: 'Types of Digital Payments',
            content: 'Different ways to pay digitally',
            keyPoints: [
              'UPI Apps: PhonePe, Google Pay, Paytm - instant bank transfers',
              'Mobile Wallets: Stored money in apps for quick payments',
              'Debit/Credit Cards: Tap, swipe, or insert for payments',
              'Internet Banking: Online transfers through bank websites',
              'QR Code Payments: Scan and pay without typing any details',
            ],
          ),
          ContentBlock(
            id: 'tip_safety_first',
            type: ContentBlockType.tip,
            title: 'Digital Payment Safety Commandments',
            content: 'Stay safe in the digital payment world',
            keyPoints: [
              'Never share your UPI PIN - it\'s like your ATM PIN, keep it secret',
              'Always verify merchant name before paying - check if it matches the shop',
              'Double-check amount and recipient before confirming payment',
              'Use strong, unique passwords for each payment app',
              'Enable app lock with fingerprint or face recognition',
              'Regularly check bank statements for unauthorized transactions',
            ],
          ),
          ContentBlock(
            id: 'case_study_digital_life',
            type: ContentBlockType.caseStudy,
            title: 'Priya\'s Digital Day',
            content:
                'Follow Priya through a typical day using digital payments:\n\n🌅 Morning: Paid ₹15 for tea using QR code\n🚌 Commute: ₹25 bus fare via UPI\n🍽️ Lunch: ₹150 restaurant bill with Google Pay\n📚 Evening: ₹500 book purchase online\n🎬 Night: ₹300 movie tickets through app\n\nTotal cash used: ₹0\nTime saved: 15 minutes (no counting change)\nTransactions tracked: All automatically recorded\nConvenience: Paid even when shops had no change!',
          ),
          ContentBlock(
            id: 'example_digital_scenarios',
            type: ContentBlockType.example,
            title: 'When Digital Payments Save the Day',
            content: 'Real situations where digital payments are lifesavers',
            examples: {
              'No change problem':
                  'Shop has no change for ₹500 note? Pay exact ₹247 digitally!',
              'Emergency money transfer':
                  'Friend needs urgent ₹2000? Send instantly via UPI',
              'Late night payments':
                  'Need to pay electricity bill at 11 PM? Do it online!',
              'Travel convenience':
                  'In another city? No local cash needed, just scan QR codes',
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'digital_q1',
            question: 'What should you NEVER share with anyone?',
            options: [
              'Your UPI ID',
              'Your UPI PIN',
              'QR code for receiving money',
            ],
            correctAnswer: 1,
            explanation:
                'Your UPI PIN is like your ATM PIN - never share it with anyone.',
            funComment: 'Digital security champion! Stay safe online! 🛡️',
          ),
          QuizQuestion(
            id: 'digital_q2',
            question: 'What makes UPI special?',
            options: [
              'Only works with one bank',
              'Works 24/7 with any bank',
              'Requires internet café',
            ],
            correctAnswer: 1,
            explanation:
                'UPI works 24/7 and connects all banks through any UPI app.',
            funComment: 'UPI expert! You understand the system! �',
          ),
          QuizQuestion(
            id: 'digital_q3',
            question:
                'What is the daily UPI transfer limit for most apps (approx standard bank limit)?',
            options: ['₹1 lakh', '₹10 lakh', '₹50,000'],
            correctAnswer: 0,
            explanation:
                'Most banks allow UPI transfers up to ₹1 lakh per day (some apps impose sub-limits).',
            funComment: 'Limit legend! You know your transaction caps! 📲',
          ),
          QuizQuestion(
            id: 'digital_q4',
            question: 'Which is safest when receiving money?',
            options: [
              'Sharing UPI PIN',
              'Letting sender scan your static receive QR',
              'Installing unknown remote access app',
            ],
            correctAnswer: 1,
            explanation:
                'You only need to show your QR / give UPI ID. Never share PIN or install suspicious apps.',
            funComment: 'Security sentinel! Scam-proof mindset! 🛡️',
          ),
          QuizQuestion(
            id: 'digital_q5',
            question: 'What happens if you enter a wrong UPI PIN repeatedly?',
            options: [
              'Account permanently closed',
              'Temporary lock / cooldown for security',
              'Money doubles as penalty',
            ],
            correctAnswer: 1,
            explanation:
                'Multiple wrong attempts cause a temporary lock to prevent fraud.',
            funComment: 'Security aware! You understand protections! 🔐',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_banks_role',
        title: 'Role of Banks',
        description:
            'Understanding how banks work and why they are essential to our economy',
        level: SkillLevel.basic,
        icon: Icons.account_balance,
        estimatedTime: '16 min',
        tags: ['Banking', 'Foundation'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_banks',
            type: ContentBlockType.intro,
            title: 'Banks: Your Money\'s Best Friend',
            content:
                'Think of banks as super-secure warehouses for money, but much more exciting! They don\'t just store your money - they help it grow, keep it safe from theft, and make it available whenever you need it. Banks are like the heart of our economy, pumping money to where it\'s needed most. Without banks, businesses couldn\'t grow, people couldn\'t buy homes, and our economy would stop working.',
          ),
          ContentBlock(
            id: 'visual_bank_services',
            type: ContentBlockType.visual,
            title: 'What Banks Do for You',
            content:
                'Banks provide numerous services that make modern life possible',
            keyPoints: [
              'Safekeeping: Protect your money from theft, loss, and damage better than any home safe',
              'Interest Earning: Pay you money for keeping your money with them (free money!)',
              'Loan Services: Help you buy big things like houses, cars, or start businesses',
              'Money Transfer: Send money across India or worldwide in minutes',
              'Investment Options: Help your money grow through fixed deposits and mutual funds',
              'Financial Advice: Guide you in making smart money decisions',
            ],
          ),
          ContentBlock(
            id: 'flashcard_bank_types',
            type: ContentBlockType.flashcard,
            title: 'Types of Banks in India',
            content: 'Different banks serve different purposes',
            keyPoints: [
              'Public Sector Banks: SBI, PNB, Bank of Baroda - government owned, extensive network, reliable',
              'Private Banks: HDFC, ICICI, Axis, Kotak - private owned, digital-first services, premium experience',
              'Small Finance Banks: Jana, Ujjivan, AU - focus on rural/semi-urban, higher FD rates',
              'Payment Banks: Airtel, Paytm, India Post - basic banking, no loans, digital payments focus',
              'Cooperative Banks: Local/regional banks - community focused, limited services',
              'Foreign Banks: Citibank, HSBC, Standard Chartered - premium services, high minimum balance',
            ],
          ),
          ContentBlock(
            id: 'case_study_bank_benefits',
            type: ContentBlockType.caseStudy,
            title: 'Ravi\'s Banking Journey',
            content:
                'Ravi, a college student, opened his first bank account with ₹1,000:\n\n📈 Month 1-12: Money earned ₹40 interest (4% annually)\n🛡️ Security: Money safe even when hostel room was robbed\n💳 Convenience: Got debit card for online shopping and ATM access\n📱 Digital: Used mobile banking to pay fees, transfer money to friends\n🎯 Goal: Saved ₹15,000 for laptop by the end of first year\n\nWithout the bank account, Ravi would have lost money twice to theft and missed earning ₹40 in free interest!',
          ),
          ContentBlock(
            id: 'tip_choosing_bank',
            type: ContentBlockType.tip,
            title: 'How to Choose Your First Bank',
            content: 'Smart criteria for selecting a bank account',
            keyPoints: [
              'Branch & ATM Network: Choose banks with good presence near home/office/college',
              'Zero Balance Accounts: Look for savings accounts with no minimum balance (PMJDY, student accounts)',
              'Digital Banking: Ensure robust mobile app, net banking, UPI integration',
              'Charges & Fees: Avoid banks with high ATM fees, SMS charges, transaction costs',
              'Customer Service: Check reviews, visit branch to assess service quality',
              'Interest Rates: Compare savings account interest rates (typically 3-4% annually)',
              'Additional Benefits: Look for free debit card, checkbook, insurance coverage',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'banks_q1',
            question: 'Why do banks pay interest on savings accounts?',
            options: [
              'Because it\'s required by law',
              'To attract customers to deposit money',
              'Only for VIP customers',
            ],
            correctAnswer: 1,
            explanation:
                'Banks pay interest to attract deposits, which they then lend to others at higher rates.',
            funComment: 'Banking brilliance! You understand the money flow! 🏦',
          ),
          QuizQuestion(
            id: 'banks_q2',
            question: 'What is the main advantage of keeping money in a bank?',
            options: [
              'Money grows very fast',
              'Safety and earning interest',
              'You can spend it faster',
            ],
            correctAnswer: 1,
            explanation:
                'Banks provide security for your money and pay interest, making it better than keeping cash at home.',
            funComment: 'Smart banker! You know why banks are important! 💡',
          ),
          QuizQuestion(
            id: 'banks_q3',
            question: 'Which regulator oversees banks in India?',
            options: ['SEBI', 'RBI', 'IRDAI'],
            correctAnswer: 1,
            explanation:
                'The Reserve Bank of India regulates and supervises banks.',
            funComment: 'Regulation ready! You know the watchdog! 👁️',
          ),
          QuizQuestion(
            id: 'banks_q4',
            question: 'What does FD stand for in banking?',
            options: ['Fixed Deposit', 'Flexible Draft', 'Finance Docket'],
            correctAnswer: 0,
            explanation:
                'FD stands for Fixed Deposit—locks funds for higher interest.',
            funComment: 'Interest optimizer! You got it! 💰',
          ),
          QuizQuestion(
            id: 'banks_q5',
            question: 'Which account type usually earns the highest rate?',
            options: [
              'Savings account',
              'Fixed deposit (longer tenure)',
              'Current account',
            ],
            correctAnswer: 1,
            explanation:
                'Fixed deposits over longer tenures generally earn higher interest than savings/current accounts.',
            funComment: 'Yield hunter! Great pick! 📈',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_how_atms_work',
        title: 'How ATMs Work',
        description:
            'Understanding ATMs and how to use them safely and efficiently',
        level: SkillLevel.basic,
        icon: Icons.local_atm,
        estimatedTime: '14 min',
        tags: ['ATM', 'Banking', 'Practical'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_atm_magic',
            type: ContentBlockType.intro,
            title: 'The Magic Money Machine',
            content:
                'ATM stands for Automated Teller Machine - essentially a robot bank teller that works 24/7! These amazing machines revolutionized banking by giving us access to our money anytime, anywhere. Before ATMs, you had to visit the bank during working hours and wait in long queues. Now, you can withdraw money at midnight, on weekends, or even while traveling to another city. It\'s like having a mini bank branch on every street corner!',
          ),
          ContentBlock(
            id: 'visual_atm_process',
            type: ContentBlockType.visual,
            title: 'How ATMs Work Behind the Scenes',
            content: 'The fascinating technology that makes ATMs possible',
            keyPoints: [
              'Card Reading: ATM reads your debit card\'s magnetic strip or chip containing account info',
              'Network Communication: Machine connects to your bank through secure internet lines',
              'PIN Verification: Your PIN is encrypted and verified with bank\'s database',
              'Cash Dispensing: Money counting mechanism dispenses exact amount from cash cassettes',
              'Transaction Recording: Every transaction is logged for your bank statement',
            ],
          ),
          ContentBlock(
            id: 'flashcard_atm_services',
            type: ContentBlockType.flashcard,
            title: 'ATM Services You Can Use',
            content: 'ATMs do much more than just give cash',
            keyPoints: [
              'Cash Withdrawal: Get money from your account anytime',
              'Balance Inquiry: Check how much money you have',
              'Mini Statement: See your last few transactions',
              'PIN Change: Update your ATM PIN for security',
              'Cash Deposit: Put money into your account (in newer ATMs)',
              'Fund Transfer: Send money to other accounts',
            ],
          ),
          ContentBlock(
            id: 'tip_atm_safety',
            type: ContentBlockType.tip,
            title: 'ATM Safety Commandments',
            content: 'Stay safe while using ATMs',
            keyPoints: [
              'Cover your PIN: Always shield the keypad when entering PIN',
              'Check surroundings: Use ATMs in well-lit, busy areas',
              'Card safety: Never let strangers help you with your card',
              'Receipt collection: Always take your receipt and card',
              'Report problems: Immediately call bank if card gets stuck',
              'Regular monitoring: Check bank statements for unauthorized withdrawals',
            ],
          ),
          ContentBlock(
            id: 'example_atm_scenarios',
            type: ContentBlockType.example,
            title: 'Smart ATM Usage Examples',
            content: 'When and how to use ATMs effectively',
            examples: {
              'Emergency cash':
                  'Need money at 11 PM for medical emergency? ATM is your lifesaver',
              'Travel money':
                  'Traveling to another city? Use any bank\'s ATM (small fee may apply)',
              'Avoid bank queues':
                  'Why wait in bank lines when ATM does it in 2 minutes?',
              'Weekend needs':
                  'Banks closed on Sunday but need cash for shopping? ATM works!',
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'atm_q1',
            question: 'What should you ALWAYS do when entering your PIN?',
            options: [
              'Enter it quickly',
              'Cover the keypad with your hand',
              'Ask someone to help',
            ],
            correctAnswer: 1,
            explanation:
                'Always cover the keypad to prevent others from seeing your PIN.',
            funComment: 'Safety first! You\'re an ATM security expert! 🛡️',
          ),
          QuizQuestion(
            id: 'atm_q2',
            question: 'What does ATM stand for?',
            options: [
              'Automatic Transfer Machine',
              'Automated Teller Machine',
              'Advanced Transaction Method',
            ],
            correctAnswer: 1,
            explanation:
                'ATM stands for Automated Teller Machine - like a robot bank teller.',
            funComment: 'ATM expert! You know your banking technology! 🤖',
          ),
          QuizQuestion(
            id: 'atm_q3',
            question:
                'What is a typical daily ATM cash withdrawal limit (varies by bank)?',
            options: ['₹10,000–₹25,000', '₹1,00,000 always', 'No limit'],
            correctAnswer: 0,
            explanation:
                'Most Indian banks set daily ATM withdrawal limits in the ₹10K–₹25K (sometimes ₹40K) range depending on card type.',
            funComment: 'Limit aware! You plan withdrawals smartly! 🧾',
          ),
          QuizQuestion(
            id: 'atm_q4',
            question: 'If ATM retains your card, what should you do first?',
            options: [
              'Leave immediately',
              'Call bank helpline / block card',
              'Give PIN to a stranger for help',
            ],
            correctAnswer: 1,
            explanation:
                'Immediately contact your bank to block the card and follow instructions.',
            funComment: 'Crisis controller! Right response! ☎️',
          ),
          QuizQuestion(
            id: 'atm_q5',
            question:
                'Which fee can you incur after exceeding free withdrawals?',
            options: [
              'ATM transaction charge per extra use',
              'Income tax penalty',
              'UPI suspension',
            ],
            correctAnswer: 0,
            explanation:
                'Banks levy nominal charges beyond free ATM transaction limits per month.',
            funComment: 'Fee fighter! You watch the limits! 💳',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_simple_budgeting',
        title: 'Simple Budgeting',
        description:
            'Learn to create your first budget and track your money flow',
        level: SkillLevel.basic,
        icon: Icons.receipt_long,
        estimatedTime: '20 min',
        tags: ['Budgeting', 'Planning', 'Essential'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_budgeting',
            type: ContentBlockType.intro,
            title: 'Your First Budget: A Money Map',
            content:
                'A budget is like a GPS for your money - it shows you where your money is going and helps you reach your financial destination. Think of it as a plan that tells every rupee what its job is before you spend it. Many people think budgeting means restricting yourself, but it\'s actually about giving yourself permission to spend on what matters most to you while ensuring you don\'t run out of money.',
          ),
          ContentBlock(
            id: 'visual_budget_basics',
            type: ContentBlockType.visual,
            title: 'Budget Building Blocks',
            content: 'Every budget has these simple components',
            keyPoints: [
              'Income: All money coming in (salary, pocket money, part-time work, gifts)',
              'Fixed Expenses: Same every month (rent, phone bill, gym membership)',
              'Variable Expenses: Changes monthly (food, transport, entertainment)',
              'Savings Goal: Money set aside for future needs and wants',
              'Emergency Buffer: Small amount for unexpected expenses',
            ],
          ),
          ContentBlock(
            id: 'flashcard_budget_steps',
            type: ContentBlockType.flashcard,
            title: 'Simple 5-Step Budgeting Process',
            content: 'Easy steps to create your first budget',
            keyPoints: [
              'Step 1: Calculate total monthly income from all sources',
              'Step 2: List all necessary expenses (needs)',
              'Step 3: Set a savings target (even ₹500 counts!)',
              'Step 4: Plan for wants with remaining money',
              'Step 5: Track actual spending vs planned budget',
            ],
          ),
          ContentBlock(
            id: 'case_study_student_budget',
            type: ContentBlockType.caseStudy,
            title: 'Anita\'s College Budget Success',
            content:
                'Anita, a college student, receives ₹8,000 monthly from family. Here\'s how she budgeted:\n\n💰 Income: ₹8,000\n🏠 Fixed: ₹3,500 (mess fees, phone bill)\n🚌 Variable: ₹2,000 (transport, snacks, stationery)\n💡 Savings: ₹1,500 (for laptop)\n🎬 Fun Money: ₹1,000 (movies, outings)\n\nResult: In 10 months, she saved ₹15,000 for a laptop while still enjoying college life!',
          ),
          ContentBlock(
            id: 'calculator_simple_budget',
            type: ContentBlockType.calculator,
            title: 'Basic Budget Calculator',
            content: 'Create your simple budget plan',
            data: {
              'type': 'budget_calculator',
              'fields': ['monthly_income', 'fixed_expenses', 'savings_goal'],
              'calculations': {
                'remaining_for_variables': 'income - fixed - savings',
                'savings_percentage': 'savings / income * 100',
              },
            },
          ),
          ContentBlock(
            id: 'tip_budget_success',
            type: ContentBlockType.tip,
            title: 'Budget Success Secrets',
            content: 'Tips to make your budget actually work',
            keyPoints: [
              'Start simple: Don\'t overcomplicate your first budget',
              'Be realistic: Include some fun money or you\'ll give up',
              'Review weekly: Check if you\'re on track every week',
              'Adjust as needed: It\'s okay to modify your budget',
              'Use apps: Try apps like Money Manager or even simple notebooks',
              'Celebrate wins: Reward yourself when you stick to your budget',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'budget_q1',
            question: 'What is the first step in creating a budget?',
            options: [
              'List all expenses',
              'Calculate total income',
              'Set savings goals',
            ],
            correctAnswer: 1,
            explanation:
                'First, you need to know how much money you have coming in each month.',
            funComment: 'Budget builder! You understand the foundation! 🏗️',
          ),
          QuizQuestion(
            id: 'budget_q2',
            question: 'Why should you include "fun money" in your budget?',
            options: [
              'It\'s required by law',
              'To make the budget realistic and sustainable',
              'Banks demand it',
            ],
            correctAnswer: 1,
            explanation:
                'Including entertainment money makes your budget realistic and helps you stick to it.',
            funComment: 'Smart budgeter! Balance is key! ⚖️',
          ),
          QuizQuestion(
            id: 'budget_q3',
            question:
                'If income is ₹10,000 and savings goal is ₹2,000, what savings rate is that?',
            options: ['10%', '15%', '20%'],
            correctAnswer: 2,
            explanation: '₹2,000 / ₹10,000 = 20% savings rate.',
            funComment: 'Ratio wizard! You crunched that fast! 🧮',
          ),
          QuizQuestion(
            id: 'budget_q4',
            question: 'Which expense is typically FIXED?',
            options: ['Monthly rent', 'Snacks', 'Mobile data top-ups'],
            correctAnswer: 0,
            explanation:
                'Rent usually remains constant month to month; snacks and data vary.',
            funComment: 'Categorization champ! Nice distinction! 📂',
          ),
          QuizQuestion(
            id: 'budget_q5',
            question: 'A realistic emergency buffer target for a student is?',
            options: [
              '6 months essential expenses',
              '24 months expenses immediately',
              'No buffer needed',
            ],
            correctAnswer: 0,
            explanation:
                'Standard guidance: build 3–6 months essential expenses; 6 months is robust.',
            funComment: 'Prepared planner! Resilience unlocked! 🛟',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_cash_vs_digital',
        title: 'Cash vs Digital',
        description: 'Understanding when to use cash and when to go digital',
        level: SkillLevel.basic,
        icon: Icons.compare_arrows,
        estimatedTime: '16 min',
        tags: ['Comparison', 'Practical', 'Modern'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_cash_digital',
            type: ContentBlockType.intro,
            title: 'The Best of Both Worlds',
            content:
                'In today\'s world, you have two main ways to pay: cash (physical money) and digital (electronic payments). Both have their superpowers and weaknesses. Smart money managers know when to use each type. It\'s not about choosing one over the other - it\'s about using the right tool for the right situation, just like you wouldn\'t use a hammer to cut paper or scissors to hit a nail!',
          ),
          ContentBlock(
            id: 'visual_cash_benefits',
            type: ContentBlockType.visual,
            title: 'When Cash is King',
            content: 'Situations where cash works better than digital',
            keyPoints: [
              'Budget Control: Physical money makes spending feel real and helps control impulses',
              'No Technology Issues: Works even when phones are dead or internet is down',
              'Universal Acceptance: Every small vendor, street food seller accepts cash',
              'Privacy: No digital trail of your purchases',
              'Emergency Backup: Always works when digital systems fail',
            ],
          ),
          ContentBlock(
            id: 'visual_digital_benefits',
            type: ContentBlockType.visual,
            title: 'When Digital Rules',
            content: 'Situations where digital payments shine',
            keyPoints: [
              'Convenience: No need to carry exact change or worry about receiving change',
              'Safety: No risk of losing physical money or getting robbed',
              'Record Keeping: Automatic transaction history for budgeting',
              'Speed: Faster than counting cash, especially for large amounts',
              'Hygiene: No handling of potentially dirty currency notes',
            ],
          ),
          ContentBlock(
            id: 'example_smart_usage',
            type: ContentBlockType.example,
            title: 'Smart Usage Scenarios',
            content: 'When to choose cash vs digital strategically',
            examples: {
              'Local markets':
                  'Cash for vegetables, fruits - vendors prefer it and you can negotiate',
              'Online shopping':
                  'Digital always - safer and often offers discounts',
              'Emergency fund':
                  'Keep some cash at home for power outages or internet issues',
              'Large purchases':
                  'Digital for electronics, bikes - easier and safer than carrying ₹50,000 cash',
            },
          ),
          ContentBlock(
            id: 'tip_balanced_approach',
            type: ContentBlockType.tip,
            title: 'The Balanced Money Strategy',
            content: 'How to use both cash and digital effectively',
            keyPoints: [
              '80-20 Rule: Use digital for 80% of transactions, cash for 20%',
              'Emergency Cash: Always keep ₹500-1000 cash for emergencies',
              'Budget Envelope: Use cash for categories where you overspend (entertainment, snacks)',
              'Digital Default: Make digital your default for bills, shopping, restaurants',
              'Travel Smart: Digital for hotels/flights, cash for local transport/food',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'cash_digital_q1',
            question: 'What is the main advantage of cash for budgeting?',
            options: [
              'It earns interest',
              'It makes spending feel real',
              'It\'s faster than digital',
            ],
            correctAnswer: 1,
            explanation:
                'Physical cash makes spending feel more real, helping with budget control.',
            funComment: 'Money psychology master! You get it! 🧠',
          ),
          QuizQuestion(
            id: 'cash_digital_q2',
            question: 'When is digital payment definitely better?',
            options: ['Buying vegetables', 'Online shopping', 'Street food'],
            correctAnswer: 1,
            explanation:
                'Online shopping requires digital payments and offers better security.',
            funComment: 'Digital native! You know when to go cashless! 💳',
          ),
          QuizQuestion(
            id: 'cash_digital_q3',
            question: 'Which is a privacy advantage of cash?',
            options: [
              'No electronic trail of purchase',
              'Earns high interest',
              'Gives cashback rewards',
            ],
            correctAnswer: 0,
            explanation:
                'Cash transactions are not digitally recorded, offering privacy.',
            funComment: 'Privacy pro! You spotted the key benefit! 🕵️',
          ),
          QuizQuestion(
            id: 'cash_digital_q4',
            question: 'Which situation strongly favors carrying some cash?',
            options: [
              'Buying vegetables from a small vendor',
              'Paying online electricity bill',
              'Booking flight tickets online',
            ],
            correctAnswer: 0,
            explanation: 'Many small vendors still prefer or only accept cash.',
            funComment: 'Situational savvy! Great judgment! 🧭',
          ),
          QuizQuestion(
            id: 'cash_digital_q5',
            question:
                'What is a good guideline for emergency physical cash at home?',
            options: ['₹500–₹1,000', '₹50,000 minimum', 'None at all'],
            correctAnswer: 0,
            explanation:
                'Keeping ₹500–₹1,000 (or slightly more) helps with outages or network failures without large risk.',
            funComment: 'Prepared thinker! Balanced approach! 🧰',
          ),
        ],
      ),
      LearningTopic(
        id: 'basic_tax_intro',
        title: 'Why We Pay Taxes',
        description:
            'Understanding taxes and where your money goes to build our nation',
        level: SkillLevel.basic,
        icon: Icons.account_balance_wallet,
        estimatedTime: '18 min',
        tags: ['Tax', 'Government', 'Civic'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_taxes',
            type: ContentBlockType.intro,
            title: 'Taxes: Building Our India Together',
            content:
                'Imagine if there were no roads, no schools, no hospitals, no police protection - life would be impossible! Taxes are like everyone in the country pooling money together to build and maintain everything we need as a society. It\'s like a huge community project where everyone contributes based on their ability, and everyone benefits. Every rupee you pay in tax comes back to serve you and your family in countless ways.',
          ),
          ContentBlock(
            id: 'infographic_tax_flow',
            type: ContentBlockType.infographic,
            title: 'Your Tax Rupee\'s Journey',
            content:
                'Follow your tax money as it transforms into public services',
            keyPoints: [
              '₹1 Tax Paid → ₹0.25 goes to Infrastructure (roads, bridges, railways)',
              '₹0.20 → Education (government schools, colleges, scholarships)',
              '₹0.20 → Healthcare (public hospitals, vaccination programs)',
              '₹0.15 → Defense (army, navy, air force protecting borders)',
              '₹0.10 → Social Programs (pension, job guarantee schemes)',
              '₹0.10 → Administration (courts, police, government offices)',
            ],
          ),
          ContentBlock(
            id: 'visual_tax_usage',
            type: ContentBlockType.visual,
            title: 'Where Your Tax Money Goes',
            content:
                'Your tax contributions fund public services that benefit everyone',
            keyPoints: [
              'Infrastructure: Roads, bridges, airports, railways that connect our nation',
              'Education: Government schools, colleges, IITs, IIMs, scholarships',
              'Healthcare: AIIMS, government hospitals, vaccination programs',
              'Defense: Army, Navy, Air Force protecting our borders and sovereignty',
              'Social Programs: Rural employment, old-age pensions, food security',
            ],
          ),
          ContentBlock(
            id: 'flashcard_tax_types',
            type: ContentBlockType.flashcard,
            title: 'Types of Taxes You Pay Daily',
            content: 'You pay taxes more often than you think!',
            keyPoints: [
              'GST: 18% on most things you buy (included in the price)',
              'Income Tax: On salary/earnings above ₹2.5 lakh per year',
              'Fuel Tax: Part of petrol/diesel price goes to government',
              'Property Tax: Annual tax on houses and buildings',
              'Entertainment Tax: On movie tickets, sports events',
              'Service Tax: On restaurants, hotels, phone bills',
            ],
          ),
          ContentBlock(
            id: 'example_everyday_taxes',
            type: ContentBlockType.example,
            title: 'Taxes in Daily Life',
            content: 'You encounter taxes more often than you think!',
            examples: {
              'GST on purchases':
                  'When you buy anything, 18% GST goes to government',
              'Income tax': 'If you earn above ₹2.5 lakh per year',
              'Fuel tax': 'Part of petrol/diesel price is tax',
              'Property tax': 'Annual tax on houses and buildings',
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'tax_q1',
            question: 'What does GST stand for?',
            options: [
              'Government Savings Tax',
              'Goods and Services Tax',
              'General State Tax',
            ],
            correctAnswer: 1,
            explanation:
                'GST stands for Goods and Services Tax - a unified tax on most products and services in India.',
            funComment: 'Tax champion! You understand the system! 📚',
          ),
          QuizQuestion(
            id: 'tax_q2',
            question: 'At what income level do you start paying income tax?',
            options: [
              'Above ₹2.5 lakh per year',
              'Above ₹5 lakh per year',
              'From the first rupee earned',
            ],
            correctAnswer: 0,
            explanation:
                'Income tax starts only after earning more than ₹2.5 lakh per year.',
            funComment: 'Smart citizen! You know your tax limits! 🇮🇳',
          ),
          QuizQuestion(
            id: 'tax_q3',
            question: 'Which indirect tax did GST replace?',
            options: [
              'Excise, VAT, Service Tax etc.',
              'Only Income Tax',
              'Property Tax',
            ],
            correctAnswer: 0,
            explanation:
                'GST subsumed multiple indirect taxes like VAT, service tax, excise duty.',
            funComment: 'Tax evolution expert! Great recall! 🔄',
          ),
          QuizQuestion(
            id: 'tax_q4',
            question: 'Section 80C allows deductions for which of these?',
            options: ['Life insurance premium', 'Restaurant bills', 'Petrol'],
            correctAnswer: 0,
            explanation:
                'Life insurance premiums qualify under Section 80C (up to ₹1.5 lakh total).',
            funComment: 'Deduction detective! You know the sections! 📘',
          ),
          QuizQuestion(
            id: 'tax_q5',
            question:
                'What is the deadline (usually) to file individual ITR without late fee?',
            options: ['31st July', '31st December', '31st March'],
            correctAnswer: 0,
            explanation:
                'For most individuals (non-audit), the due date is 31st July of the assessment year.',
            funComment: 'Deadline champ! Timely taxpayer! ⏰',
          ),
        ],
      ),
    ];
  }

  static List<LearningTopic> getIntermediateTopics() {
    return [
      LearningTopic(
        id: 'intermediate_budgeting_50_30_20',
        title: '50/30/20 Budgeting Rule',
        description:
            'Master the most popular budgeting method used by millions worldwide',
        level: SkillLevel.intermediate,
        icon: Icons.pie_chart,
        estimatedTime: '22 min',
        tags: ['Budgeting', 'Planning', 'Popular'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_budgeting',
            type: ContentBlockType.intro,
            title: 'The World\'s Favorite Budgeting Method',
            content:
                'The 50/30/20 rule is not just another budgeting method - it\'s a lifestyle philosophy that has helped millions achieve financial balance. Created by Harvard bankruptcy expert Elizabeth Warren, this rule strikes the perfect balance between living for today and securing tomorrow. Unlike complex budgets with 15+ categories, this simple three-bucket approach works because it\'s easy to remember, flexible enough for real life, and automatically builds good financial habits.',
          ),
          ContentBlock(
            id: 'visual_50_30_20_breakdown',
            type: ContentBlockType.visual,
            title: 'The Three Money Buckets',
            content:
                'How to divide your after-tax income for optimal financial health',
            keyPoints: [
              '50% for NEEDS: Essential expenses you cannot avoid (rent, groceries, utilities, minimum loan payments)',
              '30% for WANTS: Things that improve your life quality (entertainment, dining out, hobbies, gym)',
              '20% for SAVINGS & DEBT: Future security (emergency fund, investments, extra loan payments)',
            ],
          ),
          ContentBlock(
            id: 'calculator_50_30_20',
            type: ContentBlockType.calculator,
            title: '50/30/20 Budget Calculator',
            content:
                'Calculate your ideal budget allocation based on your income',
            data: {
              'type': 'budget_calculator',
              'fields': ['monthly_income'],
              'calculations': {'needs': 0.5, 'wants': 0.3, 'savings': 0.2},
            },
          ),
          ContentBlock(
            id: 'case_study_priya_transformation',
            type: ContentBlockType.caseStudy,
            title: 'Priya\'s Financial Transformation',
            content:
                'Priya, 24, earning ₹50,000/month, was spending randomly and had no savings. After applying 50/30/20:\n\n💰 Income: ₹50,000\n🏠 Needs (50%): ₹25,000 (rent ₹15K, groceries ₹6K, transport ₹4K)\n🎬 Wants (30%): ₹15,000 (movies, restaurants, shopping, hobbies)\n💎 Savings (20%): ₹10,000 (₹5K emergency fund, ₹5K SIP)\n\nResults after 18 months:\n✅ Emergency fund: ₹90,000\n✅ Investments: ₹95,000\n✅ Still enjoyed life with ₹15K fun money monthly\n✅ Felt financially secure and confident',
          ),
          ContentBlock(
            id: 'tip_customization',
            type: ContentBlockType.tip,
            title: 'Customizing 50/30/20 for Indian Context',
            content: 'Adapt the rule to fit your Indian lifestyle',
            keyPoints: [
              'High rent cities: Consider 60/25/15 if rent is unavoidable',
              'Living with family: Boost savings to 30-40% if expenses are lower',
              'Student phase: Focus 70% needs, 10% wants, 20% savings',
              'High earners: Reduce wants to 20%, increase savings to 30%',
              'Debt payoff: Temporarily use 50/20/30 (20% wants, 30% debt+savings)',
            ],
          ),
          ContentBlock(
            id: 'flashcard_needs_vs_wants',
            type: ContentBlockType.flashcard,
            title: 'Needs vs Wants: The Ultimate Guide',
            content: 'Master the art of categorizing expenses correctly',
            keyPoints: [
              'NEEDS: Rent, basic groceries, utilities, transport to work, health insurance',
              'WANTS: Dining out, entertainment, expensive clothes, gadgets, subscriptions',
              'GRAY AREA: Gym (health need vs luxury?), phone plan (basic vs premium?)',
              'INDIAN SPECIFICS: Family support (need), festivals (cultural need), gold (tradition vs investment?)',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'budget_q1',
            question: 'In the 50/30/20 rule, what percentage goes to savings?',
            options: ['15%', '20%', '25%'],
            correctAnswer: 1,
            explanation:
                'The 50/30/20 rule allocates 20% of income to savings and investments.',
            funComment:
                'Budget master! You\'re on track for financial success! 🎯',
          ),
          QuizQuestion(
            id: 'budget_q2',
            question: 'If you earn ₹40,000/month, how much should go to wants?',
            options: ['₹10,000', '₹12,000', '₹15,000'],
            correctAnswer: 1,
            explanation:
                '30% of ₹40,000 is ₹12,000 for wants and entertainment.',
            funComment: 'Math wizard! You\'ve got budgeting figured out! 🧮',
          ),
          QuizQuestion(
            id: 'budget_q3',
            question:
                'If expenses force needs to 60%, what can you adjust first?',
            options: [
              'Increase wants %',
              'Reduce wants to preserve savings',
              'Stop saving entirely',
            ],
            correctAnswer: 1,
            explanation:
                'Temporarily reduce wants to maintain at least some savings habit.',
            funComment: 'Adaptive planner! Great prioritization! 🔄',
          ),
          QuizQuestion(
            id: 'budget_q4',
            question: 'Living with parents lowers needs to 35%. Ideal action?',
            options: [
              'Increase savings above 20%',
              'Spend all extra on wants',
              'Take unnecessary loans',
            ],
            correctAnswer: 0,
            explanation:
                'Use lower fixed costs to accelerate wealth via higher savings/investing.',
            funComment: 'Opportunity optimizer! Smart leverage! 🚀',
          ),
          QuizQuestion(
            id: 'budget_q5',
            question: 'Which is a WANT, not a NEED?',
            options: [
              'Basic internet for work/study',
              'Premium OTT subscriptions',
              'Essential medicines',
            ],
            correctAnswer: 1,
            explanation: 'Premium entertainment subs are discretionary wants.',
            funComment: 'Category classifier! Sharp call! 🗂️',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_debit_credit_cards',
        title: 'Debit & Credit Cards',
        description: 'Master the power and responsibility of plastic money',
        level: SkillLevel.intermediate,
        icon: Icons.credit_card,
        estimatedTime: '25 min',
        tags: ['Cards', 'Credit', 'Essential'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_plastic_money',
            type: ContentBlockType.intro,
            title: 'The Plastic Revolution',
            content:
                'Debit and credit cards are two of the most powerful financial tools ever created. While they look similar, they work very differently and can either make you wealthy or put you in debt - the choice is yours! Understanding the difference is crucial for your financial success. A debit card is like digital cash, while a credit card is like a mini loan. Both have their place in smart money management.',
          ),
          ContentBlock(
            id: 'visual_debit_vs_credit',
            type: ContentBlockType.visual,
            title: 'Debit vs Credit: The Fundamental Difference',
            content: 'Understanding how each card type works with your money',
            keyPoints: [
              'DEBIT CARD: Uses YOUR money from bank account (like digital cash)',
              'CREDIT CARD: Uses BANK\'S money, you pay back later (like a mini loan)',
              'Debit = Immediate payment from your savings/current account',
              'Credit = Buy now, pay next month with possible interest',
              'Debit limit = Your account balance | Credit limit = Bank\'s trust in you',
            ],
          ),
          ContentBlock(
            id: 'flashcard_card_benefits',
            type: ContentBlockType.flashcard,
            title: 'Card Superpowers and Responsibilities',
            content: 'What makes cards powerful and what makes them dangerous',
            keyPoints: [
              'DEBIT BENEFITS: No debt risk, budget control, ATM access worldwide',
              'CREDIT BENEFITS: Cashback, rewards, emergency funds, credit building',
              'DEBIT RISKS: Direct account access if stolen, limited fraud protection',
              'CREDIT RISKS: Easy overspending, high interest rates (30-42% annually)',
              'CREDIT GOLDEN RULE: Only spend what you can pay back this month!',
            ],
          ),
          ContentBlock(
            id: 'case_study_card_comparison',
            type: ContentBlockType.caseStudy,
            title: 'Raj vs Simran: Two Different Card Strategies',
            content:
                'Two friends, two approaches, two very different outcomes:\n\n💳 RAJ (Credit Card User):\n• Used credit card for ₹50,000 monthly expenses\n• Paid full amount every month on time\n• Earned ₹6,000 cashback annually\n• Built excellent credit score (780)\n• Got pre-approved home loan at 7.5% rate\n\n💳 SIMRAN (Debit Card User):\n• Used debit card for all expenses\n• Never risked overspending\n• No interest charges ever\n• Excellent budget control\n• Slower credit score building\n\nBoth strategies worked because they matched their personalities!',
          ),
          ContentBlock(
            id: 'tip_smart_card_usage',
            type: ContentBlockType.tip,
            title: 'Smart Card Usage Strategies',
            content: 'How to maximize benefits while minimizing risks',
            keyPoints: [
              'Credit Card DO\'s: Pay full amount monthly, use for large purchases, collect rewards',
              'Credit Card DON\'Ts: Cash advances, minimum payments, emotional shopping',
              'Debit Card DO\'s: Daily expenses, ATM withdrawals, budget tracking',
              'Debit Card DON\'Ts: Online shopping on unsecured sites, keeping huge balances',
              'Universal Rule: Never share PIN, always check statements monthly',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'cards_q1',
            question:
                'What\'s the key difference between debit and credit cards?',
            options: [
              'Debit uses your money, credit uses bank\'s money',
              'Credit is safer than debit',
              'Debit cards don\'t work online',
            ],
            correctAnswer: 0,
            explanation:
                'Debit cards use your own money from your account, credit cards use the bank\'s money that you repay later.',
            funComment:
                'Card genius! You understand the fundamental difference! 💳',
          ),
          QuizQuestion(
            id: 'cards_q2',
            question: 'What\'s the biggest risk with credit cards?',
            options: [
              'They don\'t work internationally',
              'Easy overspending and high interest',
              'They expire too quickly',
            ],
            correctAnswer: 1,
            explanation:
                'Credit cards make it easy to overspend and charge very high interest (30-42% annually) if you don\'t pay on time.',
            funComment:
                'Risk-aware! You know how to use credit responsibly! 🛡️',
          ),
          QuizQuestion(
            id: 'cards_q3',
            question:
                'Which fee hurts if you don\'t pay full credit card bill?',
            options: [
              'Interest at 30%+ annually',
              'GST at 100%',
              'Late fee increases your credit limit automatically',
            ],
            correctAnswer: 0,
            explanation:
                'Revolving unpaid balances incur high annualized interest often 30–42%.',
            funComment: 'Cost cutter! You avoid debt traps! ✂️',
          ),
          QuizQuestion(
            id: 'cards_q4',
            question: 'Best practice for credit utilization ratio?',
            options: ['Under 30%', 'Exactly 80%', 'Always 100%'],
            correctAnswer: 0,
            explanation:
                'Keeping utilization under 30% (ideally 10%) supports a strong credit score.',
            funComment: 'Utilization guru! Score-friendly habits! 📊',
          ),
          QuizQuestion(
            id: 'cards_q5',
            question: 'Which transaction is MOST risky on credit card?',
            options: [
              'Cash advance at ATM',
              'Paying utility bill online on official portal',
              'Buying groceries at a reputed store',
            ],
            correctAnswer: 0,
            explanation:
                'Cash advances incur immediate interest + fees; avoid unless emergency.',
            funComment: 'Risk radar ON! Smart avoidance! 🛑',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_credit_score',
        title: 'Credit Score & CIBIL',
        description:
            'Understanding credit scores and building your financial reputation',
        level: SkillLevel.intermediate,
        icon: Icons.credit_score,
        estimatedTime: '24 min',
        tags: ['Credit', 'CIBIL', 'Critical'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_credit_score',
            type: ContentBlockType.intro,
            title: 'Your Financial Reputation Score',
            content:
                'Imagine if every promise you made, every commitment you kept (or broke) was recorded forever. That\'s exactly what a credit score does for your financial life! Your CIBIL score is like your financial character certificate - it tells banks, employers, and even landlords how trustworthy you are with money. A good credit score can save you lakhs in interest, while a poor score can cost you opportunities and money.',
          ),
          ContentBlock(
            id: 'visual_score_ranges',
            type: ContentBlockType.visual,
            title: 'CIBIL Score Decode: What Your Number Means',
            content:
                'Understanding the impact of different credit score ranges',
            keyPoints: [
              '750-900: EXCELLENT - Best rates, instant approvals, premium credit cards eligibility',
              '700-749: GOOD - Competitive rates, easy approvals, most loan products available',
              '650-699: FAIR - Higher rates, moderate approvals, limited premium products',
              '600-649: POOR - High interest rates, strict scrutiny, co-signer may be required',
              'Below 600: VERY POOR - Most applications rejected, secured products only',
              'No Credit History: Treated as high risk, start with secured credit card or small loans',
            ],
          ),
          ContentBlock(
            id: 'flashcard_score_factors',
            type: ContentBlockType.flashcard,
            title: 'What Affects Your Credit Score',
            content: 'The five factors that determine your CIBIL score',
            keyPoints: [
              'Payment History (35%): Pay all bills on time - even ₹100 late payment hurts score',
              'Credit Utilization (30%): Keep credit card usage below 30% of limit (10% is ideal)',
              'Credit History Length (15%): Keep old accounts open, oldest account significantly matters',
              'Credit Mix (10%): Have different types - credit cards, term loans, EMIs show responsibility',
              'New Credit Inquiries (10%): Space out loan applications by 6+ months, avoid multiple inquiries',
              'Special factors: Loan settlements, write-offs severely damage score for 7 years',
            ],
          ),
          ContentBlock(
            id: 'tip_improve_score',
            type: ContentBlockType.tip,
            title: 'Credit Score Improvement Masterclass',
            content: 'Proven strategies to boost your creditworthiness',
            keyPoints: [
              'Pay EVERYTHING on time: Set automatic payments for minimum amounts, never miss due dates',
              'Credit utilization under 10%: If limit is ₹1L, use max ₹10K per month for best score',
              'Keep old cards active: Use once every 6 months to prevent closure, don\'t cancel old cards',
              'Monitor credit reports: Check CIBIL/Experian/Equifax reports every 6 months for errors',
              'Diversify credit types: Credit card + personal loan + EMI shows mature credit handling',
              'Dispute errors immediately: Incorrect information can be disputed online within 30 days',
              'Avoid multiple inquiries: Each loan application creates "hard inquiry" - limit to genuine needs',
              'Consider secured credit cards: If low score, start rebuilding with secured card (FD-backed)',
            ],
          ),
          ContentBlock(
            id: 'case_study_amit_recovery',
            type: ContentBlockType.caseStudy,
            title: 'Amit\'s Credit Score Comeback Story',
            content:
                'Amit, 26, had a dismal 580 credit score due to missed payments and maxed-out cards. His home loan rejected twice:\n\n🔴 STARTING POINT: CIBIL 580\n• Credit cards: ₹1.2L debt across 3 cards (95% utilization)\n• Personal loan: 3 missed EMIs in 6 months\n• Home loan applications: Rejected by SBI and HDFC\n\n📋 24-MONTH RECOVERY PLAN:\n• Month 1-3: Set up automatic minimum payments, stopped using credit cards\n• Month 4-8: Balance transfer to reduce interest from 42% to 15% annually\n• Month 9-12: Paid down utilization from 95% to 25%, score jumped to 650\n• Month 13-18: Maintained 10% utilization, added small personal loan (on-time payments)\n• Month 19-24: Score reached 780, got pre-approved everywhere\n\n🟢 FINAL RESULT: CIBIL 780!\n💰 HOME LOAN IMPACT:\n• Previous rejection: Would have paid 11-12% interest\n• New approval: Got 8.75% interest rate\n• Loan amount: ₹50L for 20 years\n• Monthly savings: ₹8,500 EMI difference\n• Lifetime savings: ₹20.4L over loan tenure!\n\nKey insight: 24 months of discipline = ₹20L+ savings',
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'credit_q1',
            question: 'What is considered an excellent CIBIL score?',
            options: ['Above 700', 'Above 750', 'Above 650'],
            correctAnswer: 1,
            explanation:
                'A CIBIL score above 750 is considered excellent and gets you the best loan terms.',
            funComment: 'Credit champion! You understand the score game! 🏆',
          ),
          QuizQuestion(
            id: 'credit_q2',
            question:
                'What\'s the most important factor affecting credit score?',
            options: ['Credit utilization', 'Payment history', 'Credit mix'],
            correctAnswer: 1,
            explanation:
                'Payment history accounts for 35% of your credit score - paying on time is most important.',
            funComment: 'Credit expert! Payment history is king! 👑',
          ),
          QuizQuestion(
            id: 'credit_q3',
            question: 'Opening many loan/credit accounts quickly causes?',
            options: [
              'Higher score immediately',
              'Multiple hard inquiries lowering score',
              'Government subsidy',
            ],
            correctAnswer: 1,
            explanation:
                'Several hard inquiries in short time can reduce your score.',
            funComment: 'Score protector! You space applications! 🛡️',
          ),
          QuizQuestion(
            id: 'credit_q4',
            question: 'Ideal credit card utilization for best score boost?',
            options: ['10% or less', '60%', '90%'],
            correctAnswer: 0,
            explanation:
                'Lower utilization (single digits) signals strong credit discipline.',
            funComment: 'Discipline dynamo! Stellar habits! ⭐',
          ),
          QuizQuestion(
            id: 'credit_q5',
            question: 'Which action IMPROVES score over time?',
            options: [
              'On-time full payments',
              'Ignoring credit report errors',
              'Closing oldest credit card',
            ],
            correctAnswer: 0,
            explanation:
                'Consistent on-time payments drive long-term score improvement.',
            funComment: 'Payment pro! Reliability pays! ✅',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_loans_and_emis',
        title: 'Loans and EMIs',
        description:
            'Understanding different types of loans and how EMI calculations work',
        level: SkillLevel.intermediate,
        icon: Icons.account_balance,
        estimatedTime: '28 min',
        tags: ['Loans', 'EMI', 'Debt'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_loans',
            type: ContentBlockType.intro,
            title: 'Loans: Borrowing Your Future Income Today',
            content:
                'A loan is essentially buying something today with money you\'ll earn tomorrow. It\'s one of the most powerful financial tools that can help you achieve big goals (like buying a home) or destroy your finances (if used carelessly). Understanding loans is crucial because most Indians will take multiple loans during their lifetime - education loans, home loans, car loans, personal loans.',
          ),
          ContentBlock(
            id: 'visual_loan_types',
            type: ContentBlockType.visual,
            title: 'Types of Loans in India',
            content: 'Different loans for different life situations',
            keyPoints: [
              'HOME LOAN: Lowest interest (8.5-9.5%), longest tenure (30 years), tax benefits under 24B & 80C',
              'EDUCATION LOAN: Moderate interest (9.5-13.5%), moratorium period, tax benefits under 80E',
              'CAR LOAN: Moderate interest (8.5-12%), shorter tenure (7 years), vehicle as collateral',
              'PERSONAL LOAN: Highest interest (11-20%), no collateral, quick approval, higher risk for lender',
              'GOLD LOAN: Low interest (8-12%), quick approval, gold as security, popular in India',
              'BUSINESS LOAN: Variable rates (12-18%), for entrepreneurs, requires business plan & financials',
            ],
          ),
          ContentBlock(
            id: 'flashcard_emi_breakdown',
            type: ContentBlockType.flashcard,
            title: 'EMI: The Magic and Mathematics',
            content: 'Understanding how your monthly payments work',
            keyPoints: [
              'EMI = Principal + Interest divided over loan tenure',
              'Early EMIs = More interest, less principal repayment',
              'Later EMIs = More principal, less interest repayment',
              'Lower EMI = Longer tenure = More total interest paid',
              'Higher EMI = Shorter tenure = Less total interest paid',
            ],
          ),
          ContentBlock(
            id: 'calculator_emi',
            type: ContentBlockType.calculator,
            title: 'EMI Calculator',
            content: 'Calculate your loan EMI and total interest',
            data: {
              'type': 'emi_calculator',
              'fields': ['loan_amount', 'interest_rate', 'tenure_years'],
              'formula': 'emi_calculation',
            },
          ),
          ContentBlock(
            id: 'case_study_smart_borrowing',
            type: ContentBlockType.caseStudy,
            title: 'Priya\'s Smart Loan Strategy',
            content:
                'Priya needed ₹25 lakhs for MBA from top B-school. Smart comparison:\n\n📊 OPTION 1 - Education Loan (SBI):\n• Interest: 10.5% per annum (current rates)\n• EMI: ₹32,800 for 10 years\n• Total payment: ₹39.4 lakhs\n• Tax benefits: ₹2.1L interest deduction under 80E\n• Effective cost: ₹37.3L after tax savings\n• Credit score: Excellent building opportunity\n\n📊 OPTION 2 - Personal Loan:\n• Interest: 16% per annum\n• EMI: ₹41,500 for 8 years\n• Total payment: ₹39.8 lakhs\n• No tax benefits\n• Higher monthly burden\n\n📊 OPTION 3 - Family Support + Part Education Loan:\n• Family contribution: ₹15L (no interest)\n• Education loan: ₹10L at 10.5%\n• EMI: ₹13,100 for 10 years\n• Total cost: ₹30.7L\n\n🎯 PRIYA\'S CHOICE: Option 3 (Hybrid approach)\n💡 WHY: Lowest total cost + manageable EMI + some credit building\n🏆 RESULT: Saved ₹6.6L vs pure education loan, ₹9.1L vs personal loan',
          ),
          ContentBlock(
            id: 'tip_smart_borrowing',
            type: ContentBlockType.tip,
            title: 'Golden Rules of Smart Borrowing',
            content: 'How to borrow responsibly and beneficially',
            keyPoints: [
              'Borrow for ASSETS not consumption: Home/education (YES), vacation/wedding (be careful)',
              'Interest rate shopping: Compare across banks, NBFCs - even 0.5% difference saves lakhs',
              'Read fine print: Processing fees (0.5-2%), prepayment charges, late payment penalties',
              'EMI-to-income ratio: Keep total EMIs under 40% of net monthly income for comfort',
              'Loan tenure impact: Longer tenure = lower EMI but higher total interest paid',
              'Prepayment strategy: Use bonuses/windfalls to reduce principal, saves significant interest',
              'CIBIL score impact: Higher score (750+) gets better rates, negotiate using your score',
              'Co-applicant advantage: Spouse/parent as co-applicant can improve loan terms',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'loans_q1',
            question: 'Which loan typically has the lowest interest rate?',
            options: ['Personal loan', 'Home loan', 'Credit card'],
            correctAnswer: 1,
            explanation:
                'Home loans have the lowest interest rates (7-9%) because they are secured by property.',
            funComment: 'Loan expert! You know your rates! 🏠',
          ),
          QuizQuestion(
            id: 'loans_q2',
            question: 'What should be the maximum EMI as percentage of income?',
            options: ['30%', '40%', '50%'],
            correctAnswer: 1,
            explanation:
                'Financial experts recommend keeping total EMIs below 40% of monthly income.',
            funComment: 'Smart borrower! You understand limits! 📊',
          ),
          QuizQuestion(
            id: 'loans_q3',
            question: 'Prepaying a loan early usually reduces?',
            options: [
              'Total interest paid',
              'Principal instantly increases',
              'CIBIL score resets to 0',
            ],
            correctAnswer: 0,
            explanation:
                'Early prepayments cut outstanding principal, lowering future interest.',
            funComment: 'Interest slayer! Smart savings! ⚔️',
          ),
          QuizQuestion(
            id: 'loans_q4',
            question: 'Which factor MOST influences home loan interest offer?',
            options: ['Credit score', 'Favorite color', 'ATM PIN'],
            correctAnswer: 0,
            explanation:
                'Higher credit score leads to better negotiated loan rates.',
            funComment: 'Negotiation ninja! You leverage your score! 🧾',
          ),
          QuizQuestion(
            id: 'loans_q5',
            question:
                'Education loan interest is deductible under which section?',
            options: ['Section 80E', 'Section 24B', 'Section 80D'],
            correctAnswer: 0,
            explanation:
                'Section 80E allows deduction of interest on education loans (no principal limit).',
            funComment: 'Tax-smart student! Benefit unlocked! 🎓',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_pan_card',
        title: 'PAN Card Essentials',
        description:
            'Understanding PAN card importance and usage in financial transactions',
        level: SkillLevel.intermediate,
        icon: Icons.credit_card_outlined,
        estimatedTime: '16 min',
        tags: ['PAN', 'Documentation', 'Legal'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_pan',
            type: ContentBlockType.intro,
            title: 'PAN: Your Financial Identity Card',
            content:
                'PAN (Permanent Account Number) is like your financial Aadhaar - a unique 10-character code that identifies you to the Income Tax Department. It\'s not just a card; it\'s your gateway to the formal financial system. Without PAN, you can\'t open bank accounts, invest in mutual funds, buy insurance, or do most major financial transactions. It\'s essentially your passport to financial citizenship in India.',
          ),
          ContentBlock(
            id: 'visual_pan_importance',
            type: ContentBlockType.visual,
            title: 'Why PAN is Non-Negotiable',
            content: 'PAN card is mandatory for various financial activities',
            keyPoints: [
              'Bank Account: Required for opening savings/current accounts above certain limits',
              'Investments: Mandatory for mutual funds, stocks, insurance, FD above ₹50,000',
              'Tax Filing: Essential for filing income tax returns and claiming refunds',
              'Large Transactions: Required for cash transactions above ₹50,000',
              'Property Purchase: Mandatory for buying/selling property',
              'Credit Cards: Banks need PAN for issuing credit cards',
            ],
          ),
          ContentBlock(
            id: 'flashcard_pan_format',
            type: ContentBlockType.flashcard,
            title: 'Decoding Your PAN Number',
            content: 'Understanding what each character in PAN means',
            keyPoints: [
              'Format: ABCDE1234F (10 characters total)',
              'First 5: Letters representing area code and AO code',
              'Next 4: Numbers (unique sequence for individual)',
              'Last 1: Letter (check digit for validation)',
              'Example: ABCDE1234F means valid PAN format',
              'Never share PAN with unofficial websites or callers',
            ],
          ),
          ContentBlock(
            id: 'tip_pan_safety',
            type: ContentBlockType.tip,
            title: 'PAN Card Safety and Best Practices',
            content: 'How to use and protect your PAN card',
            keyPoints: [
              'Keep physical and digital copies safely stored',
              'Never share PAN details on unsecured websites',
              'Link PAN with Aadhaar to avoid complications',
              'Update address/details promptly when they change',
              'Be careful of PAN-related fraud calls/emails',
              'Check official NSDL/UTIITSL websites for PAN services only',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'pan_q1',
            question: 'How many characters does a PAN number have?',
            options: ['8', '10', '12'],
            correctAnswer: 1,
            explanation:
                'PAN has exactly 10 characters in the format ABCDE1234F.',
            funComment: 'PAN expert! You know the format! 🆔',
          ),
          QuizQuestion(
            id: 'pan_q2',
            question: 'For which transaction is PAN NOT required?',
            options: [
              'Opening bank account',
              'Buying groceries for ₹500',
              'Mutual fund investment',
            ],
            correctAnswer: 1,
            explanation:
                'PAN is not required for small daily transactions like buying groceries.',
            funComment: 'Practical thinker! You know when PAN matters! 🛒',
          ),
          QuizQuestion(
            id: 'pan_q3',
            question: 'PAN primarily helps the government track?',
            options: [
              'Academic grades',
              'High-value financial transactions',
              'Vaccination records',
            ],
            correctAnswer: 1,
            explanation:
                'PAN links individuals to financial/tax transactions for compliance.',
            funComment: 'Compliance ace! You get the purpose! 📑',
          ),
          QuizQuestion(
            id: 'pan_q4',
            question: 'Which pair is correct?',
            options: [
              'PAN - Income Tax | Aadhaar - Identity',
              'PAN - Driving | Aadhaar - Car ownership',
              'PAN - Passport issuance only',
            ],
            correctAnswer: 0,
            explanation:
                'PAN is for tax/finance tracking, Aadhaar is broad identity.',
            funComment: 'Document decoder! Great mapping! 🗂️',
          ),
          QuizQuestion(
            id: 'pan_q5',
            question: 'Not linking PAN with Aadhaar may result in?',
            options: [
              'PAN becoming inoperative',
              'Automatic higher credit score',
              'Bonus tax refund',
            ],
            correctAnswer: 0,
            explanation:
                'Failure to link can render PAN inoperative impacting financial transactions.',
            funComment: 'Deadline guardian! You avoid blocks! 🔗',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_income_tax_basics',
        title: 'Income Tax Basics',
        description:
            'Understanding income tax slabs, calculations, and your tax obligations',
        level: SkillLevel.intermediate,
        icon: Icons.calculate,
        estimatedTime: '26 min',
        tags: ['Tax', 'Income', 'Essential'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_income_tax',
            type: ContentBlockType.intro,
            title: 'Income Tax: Your Contribution to Nation Building',
            content:
                'Income tax is not just a legal obligation - it\'s your direct contribution to India\'s development. Every rupee you pay in income tax funds infrastructure, education, healthcare, and defense. Understanding income tax helps you plan your finances better, maximize savings through legal deductions, and avoid penalties. It\'s also your first step toward becoming a responsible, tax-paying citizen.',
          ),
          ContentBlock(
            id: 'visual_tax_slabs_detailed',
            type: ContentBlockType.visual,
            title: 'Income Tax Slabs Explained (FY 2024-25 Current Rates)',
            content:
                'Updated tax rates under both regimes for accurate planning',
            keyPoints: [
              'NEW REGIME: ₹0-₹3L (0%), ₹3L-₹7L (5%), ₹7L-₹10L (10%), ₹10L-₹12L (15%), ₹12L-₹15L (20%), ₹15L+ (30%)',
              'OLD REGIME: ₹0-₹2.5L (0%), ₹2.5L-₹5L (5%), ₹5L-₹10L (20%), ₹10L+ (30%)',
              'New = Higher basic exemption but limited deductions',
              'Old = Lower exemption but comprehensive deductions (80C, 80D, HRA, etc.)',
              'Standard Deduction: ₹50,000 in New Regime, ₹50,000 in Old Regime',
              'Annual choice: Can switch between regimes each financial year',
            ],
          ),
          ContentBlock(
            id: 'calculator_tax_comprehensive',
            type: ContentBlockType.calculator,
            title: 'Comprehensive Income Tax Calculator',
            content: 'Calculate your tax under both regimes and compare',
            data: {
              'type': 'tax_calculator',
              'fields': ['annual_income', 'regime', 'deductions'],
              'slabs': {
                'new': [
                  {'min': 0, 'max': 300000, 'rate': 0},
                  {'min': 300001, 'max': 600000, 'rate': 0.05},
                  {'min': 600001, 'max': 900000, 'rate': 0.10},
                  {'min': 900001, 'max': 1200000, 'rate': 0.15},
                ],
                'old': [
                  {'min': 0, 'max': 250000, 'rate': 0},
                  {'min': 250001, 'max': 500000, 'rate': 0.05},
                  {'min': 500001, 'max': 1000000, 'rate': 0.20},
                ],
              },
            },
          ),
          ContentBlock(
            id: 'example_tax_scenarios_detailed',
            type: ContentBlockType.example,
            title: 'Real Tax Calculation Examples',
            content: 'See how much tax different salary levels actually pay',
            examples: {
              'Fresh Graduate (₹4L)':
                  'New Regime: ₹2,500/year | Old Regime: ₹7,500/year | Choose NEW (87% tax savings)',
              'Software Engineer (₹8L)':
                  'New Regime: ₹25,000/year | Old Regime: ₹42,500/year | Choose NEW (41% savings)',
              'Senior Professional (₹15L)':
                  'New Regime: ₹1,12,500/year | Old Regime: ₹1,75,000/year | Best choice depends on deductions',
              'Manager Level (₹25L)':
                  'New Regime: ₹3,12,500/year | Old Regime: ₹4,25,000/year | Evaluate based on investments',
            },
          ),
          ContentBlock(
            id: 'flashcard_tax_terms',
            type: ContentBlockType.flashcard,
            title: 'Essential Tax Terms Everyone Should Know',
            content: 'Master the vocabulary of income tax',
            keyPoints: [
              'Gross Income: Total income before any deductions',
              'Taxable Income: Income after all deductions and exemptions',
              'TDS: Tax Deducted at Source by employer/bank',
              'ITR: Income Tax Return filed annually by March 31',
              'Refund: Money back when TDS > actual tax liability',
              'Assessment Year: Year following the financial year',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'tax_q1',
            question: 'Up to what income is tax-free in the new regime?',
            options: ['₹2.5 lakh', '₹3 lakh', '₹3.5 lakh'],
            correctAnswer: 1,
            explanation:
                'Income up to ₹3 lakh per year is completely tax-free in the new tax regime.',
            funComment: 'Tax smarty! You know your exemptions! 💡',
          ),
          QuizQuestion(
            id: 'tax_q2',
            question: 'What does TDS stand for?',
            options: [
              'Tax Deduction Scheme',
              'Tax Deducted at Source',
              'Total Deductible Sum',
            ],
            correctAnswer: 1,
            explanation:
                'TDS means Tax Deducted at Source - tax deducted by employer or bank before paying you.',
            funComment: 'TDS expert! You understand the system! 📊',
          ),
          QuizQuestion(
            id: 'tax_q3',
            question:
                'Standard deduction for salaried individuals (FY 24-25) is?',
            options: ['₹25,000', '₹50,000', '₹75,000'],
            correctAnswer: 1,
            explanation:
                'Standard deduction currently is ₹50,000 for salaried individuals.',
            funComment: 'Payroll pro! You know the basics! 🧾',
          ),
          QuizQuestion(
            id: 'tax_q4',
            question: 'Which income is tax-exempt for individuals?',
            options: [
              'Agricultural income (subject to rules)',
              'Lottery winnings',
              'Salary',
            ],
            correctAnswer: 0,
            explanation:
                'Agricultural income is generally exempt though considered for rate calculations.',
            funComment: 'Exemption explorer! Good catch! 🌾',
          ),
          QuizQuestion(
            id: 'tax_q5',
            question:
                'Form used to report salary + other income (common individuals) is?',
            options: [
              'ITR-1/ITR-2 depending on sources',
              'GST-3B',
              'Form 16 is the return',
            ],
            correctAnswer: 0,
            explanation:
                'ITR-1 (Sahaj) or ITR-2 depending on income heads; Form 16 is a TDS certificate, not the return.',
            funComment: 'Filing fluent! You know the forms! 📝',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_gst_explained',
        title: 'GST Explained',
        description: 'Understanding GST and its impact on your daily purchases',
        level: SkillLevel.intermediate,
        icon: Icons.receipt,
        estimatedTime: '20 min',
        tags: ['GST', 'Tax', 'Shopping'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_gst',
            type: ContentBlockType.intro,
            title: 'GST: One Nation, One Tax Revolution',
            content:
                'GST (Goods and Services Tax) is India\'s biggest tax reform since independence. Before GST, you paid multiple taxes - VAT, service tax, excise duty, and many others. GST simplified everything into one unified tax system. Every time you buy something or use a service, GST is included in the price. Understanding GST helps you make informed purchasing decisions and understand why prices are what they are.',
          ),
          ContentBlock(
            id: 'visual_gst_rates',
            type: ContentBlockType.visual,
            title: 'GST Rate Structure in India',
            content: 'Different products and services have different GST rates',
            keyPoints: [
              '0% GST: Essential items (fruits, vegetables, milk, bread, educational books, medical services)',
              '5% GST: Household necessities (sugar, tea, spices, branded food items, coal, medicines)',
              '12% GST: Standard items (mobile phones, processed foods, ayurvedic medicines, business class air travel)',
              '18% GST: Most services (restaurants, telecom, banking, IT services, AC/non-AC hotels)',
              '28% GST: Luxury items (cars, tobacco, aerated drinks, luxury hotels, cinema tickets)',
              'Special rates: Gold 3%, Rough diamonds 0.25%, Petrol/Diesel state-specific taxes',
            ],
          ),
          ContentBlock(
            id: 'flashcard_gst_impact',
            type: ContentBlockType.flashcard,
            title: 'How GST Affects Your Daily Life',
            content: 'Understanding GST in everyday scenarios',
            keyPoints: [
              'Restaurant Bill: 18% GST on food (but 5% if bill under ₹1000)',
              'Movie Tickets: 18% GST on entertainment',
              'Mobile Recharge: 18% GST on telecom services',
              'Grocery Shopping: Mixed rates - vegetables 0%, packaged foods 5-18%',
              'Online Shopping: GST included in displayed price (no surprise charges)',
              'Cab Rides: 5% GST on taxi services',
            ],
          ),
          ContentBlock(
            id: 'tip_gst_smart_shopping',
            type: ContentBlockType.tip,
            title: 'GST-Smart Shopping Tips',
            content: 'How to shop smartly keeping GST in mind',
            keyPoints: [
              'Compare inclusive prices: Always compare final prices after GST, not base prices',
              'Buy essentials smartly: Fresh vegetables (0% GST) vs packaged (5-12% GST)',
              'Restaurant strategy: Local eateries may not charge GST if turnover < ₹40L annually',
              'Online vs offline: Prices include GST, but check for additional delivery charges',
              'Bulk purchases: Consider GST impact on large purchases (electronics, appliances)',
              'Business expenses: Keep GST receipts if you\'re a business owner for input tax credit',
              'Seasonal advantage: Festival discounts may offset higher GST on certain items',
            ],
          ),
          ContentBlock(
            id: 'case_study_gst_impact',
            type: ContentBlockType.caseStudy,
            title: 'Rahul\'s GST-Aware Shopping Month',
            content:
                'How Rahul saved ₹2,400 annually by being GST-smart:\n\n🛒 MONTH 1: Bought vegetables from local vendor (0% GST) vs supermarket packaged vegetables (5% GST)\nMonthly grocery bill: ₹4,000 → Saved ₹200/month\n\n🍕 MONTH 2: Chose local restaurant (turnover < ₹40L, no GST) over branded chain (18% GST)\nDining expenses: ₹2,000/month → Saved ₹360/month\n\n📱 MONTH 3: Compared smartphone prices across platforms including GST\niPhone purchase: ₹80,000 → Saved ₹1,200 by buying during sale\n\n🎬 MONTH 4: Planned movie outings during weekday discounts\nEntertainment: 18% GST on lower base price → Saved ₹150/month\n\n🚗 ANNUAL INSIGHT: For car purchase (₹10L), planned during festive season\nGST savings through dealer discounts: ₹50,000\n\n💡 KEY LEARNING: GST awareness saved ₹2,400 annually on regular expenses + ₹50,000 on big purchase!',
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'gst_q1',
            question: 'What is the GST rate on most restaurant bills?',
            options: ['5%', '12%', '18%'],
            correctAnswer: 2,
            explanation:
                'Most restaurants charge 18% GST, except those with annual turnover below ₹20 lakhs.',
            funComment: 'GST guru! You know your rates! 🍽️',
          ),
          QuizQuestion(
            id: 'gst_q2',
            question: 'Which items have 0% GST?',
            options: [
              'Luxury cars',
              'Essential items like bread and milk',
              'Mobile phones',
            ],
            correctAnswer: 1,
            explanation:
                'Essential items like bread, milk, and vegetables have 0% GST to keep them affordable.',
            funComment: 'Smart shopper! You know your essentials! 🥛',
          ),
          QuizQuestion(
            id: 'gst_q3',
            question:
                'Gold jewellery typically attracts which GST rate on value?',
            options: ['0.25%', '3%', '18%'],
            correctAnswer: 1,
            explanation: 'Gold attracts 3% GST (plus making charges 5%).',
            funComment: 'Precious picker! Golden knowledge! 🪙',
          ),
          QuizQuestion(
            id: 'gst_q4',
            question: 'GST primarily replaced which approach?',
            options: [
              'Multiple cascading indirect taxes',
              'Direct tax on salaries only',
              'Only customs duty',
            ],
            correctAnswer: 0,
            explanation:
                'GST unified various cascading indirect taxes into one system.',
            funComment: 'Reform researcher! You get the overhaul! 🔄',
          ),
          QuizQuestion(
            id: 'gst_q5',
            question: 'Input Tax Credit (ITC) lets businesses?',
            options: [
              'Claim credit for GST paid on inputs',
              'Avoid keeping invoices',
              'Skip filing returns',
            ],
            correctAnswer: 0,
            explanation:
                'ITC allows set-off of GST paid on purchases against GST collected on sales.',
            funComment: 'Compliance champ! ITC unlocked! 🔑',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_saving_vs_investing',
        title: 'Saving vs Investing',
        description:
            'Understanding the crucial difference between saving and investing',
        level: SkillLevel.intermediate,
        icon: Icons.trending_up,
        estimatedTime: '24 min',
        tags: ['Investment', 'Strategy', 'Growth'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_save_invest',
            type: ContentBlockType.intro,
            title: 'The Great Money Multiplication Strategy',
            content:
                'Saving and investing are both important, but they serve different purposes in your financial journey. Saving is like building a foundation - it provides security and stability. Investing is like constructing floors above that foundation - it helps your money grow and beat inflation. The key is knowing when to save and when to invest. Most successful people do both simultaneously throughout their lives.',
          ),
          ContentBlock(
            id: 'visual_save_vs_invest',
            type: ContentBlockType.visual,
            title: 'Saving vs Investing: The Core Differences',
            content:
                'Understanding the fundamental differences between saving and investing',
            keyPoints: [
              'SAVING: Low risk, low returns (3-6%), immediate access, preserves money',
              'INVESTING: Higher risk, higher returns (8-15%), medium to long term, grows money',
              'Saving Purpose: Emergency fund, short-term goals, safety net',
              'Investing Purpose: Long-term wealth, beating inflation, achieving big goals',
              'Timeline: Save for 0-2 years, invest for 3+ years',
            ],
          ),
          ContentBlock(
            id: 'flashcard_when_to_save',
            type: ContentBlockType.flashcard,
            title: 'When to Save vs When to Invest',
            content: 'Strategic decision-making for your money',
            keyPoints: [
              'SAVE WHEN: Building emergency fund, goal within 2 years, need guaranteed returns',
              'INVEST WHEN: Goal is 3+ years away, want to beat inflation, can handle volatility',
              'SAVE FOR: Emergency fund, vacation next year, bike down payment',
              'INVEST FOR: Retirement, child\'s education, house after 10 years',
              'GOLDEN RULE: Save first (emergency fund), then invest the rest',
            ],
          ),
          ContentBlock(
            id: 'case_study_smart_strategy',
            type: ContentBlockType.caseStudy,
            title: 'Priya\'s Smart Money Strategy',
            content:
                'How Priya balanced saving and investing:\n\n💰 Monthly Income: ₹60,000\n\n💾 SAVING STRATEGY (₹15,000/month):\n• Emergency Fund: ₹8,000 in savings account (6 months expenses)\n• Short-term goals: ₹7,000 in FD (vacation in 18 months)\n\n📈 INVESTING STRATEGY (₹12,000/month):\n• SIP in equity mutual funds: ₹8,000 (retirement in 30 years)\n• PPF: ₹4,000 (tax saving + long-term wealth)\n\n🎯 RESULTS after 5 years:\n• Emergency fund: ₹3 lakhs (safety achieved)\n• Investments: ₹9.5 lakhs (compounding magic)\n• Total wealth: ₹12.5 lakhs vs ₹9 lakhs if only saved!',
          ),
          ContentBlock(
            id: 'tip_balanced_approach',
            type: ContentBlockType.tip,
            title: 'The Balanced Money Formula',
            content: 'How to optimally divide between saving and investing',
            keyPoints: [
              'Step 1: Build emergency fund equal to 6 months expenses',
              'Step 2: Save for goals within 2 years in FD/savings',
              'Step 3: Invest remaining money for long-term goals',
              'Ratio guide: 30% saving, 70% investing (after emergency fund)',
              'Risk tolerance: Conservative = 50-50, Aggressive = 20-80',
              'Review annually: Rebalance based on life changes',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'save_invest_q1',
            question: 'What should you build first?',
            options: [
              'Investment portfolio',
              'Emergency fund',
              'Retirement corpus',
            ],
            correctAnswer: 1,
            explanation:
                'Always build an emergency fund first before investing, as it provides financial security.',
            funComment: 'Financial foundation expert! Safety first! 🛡️',
          ),
          QuizQuestion(
            id: 'save_invest_q2',
            question: 'For a goal 5 years away, you should:',
            options: [
              'Only save in FD',
              'Only invest in stocks',
              'Mix of saving and investing',
            ],
            correctAnswer: 2,
            explanation:
                'For medium-term goals (3-7 years), a mix of saving and investing provides balance of safety and growth.',
            funComment: 'Strategic thinker! You understand timing! ⏰',
          ),
          QuizQuestion(
            id: 'save_invest_q3',
            question: 'PPF is best described as?',
            options: [
              'Short-term speculative investment',
              'Government-backed long-term savings with tax benefit',
              'Daily trading account',
            ],
            correctAnswer: 1,
            explanation:
                'PPF is a 15-year government-backed scheme with tax-free interest.',
            funComment: 'Long-term loyalist! Solid choice! 🏛️',
          ),
          QuizQuestion(
            id: 'save_invest_q4',
            question: 'Inflation mainly erodes?',
            options: ['Purchasing power', 'Gold purity', 'Bank credibility'],
            correctAnswer: 0,
            explanation:
                'Inflation reduces the purchasing power of money over time.',
            funComment: 'Economics ace! You get real returns! 📉',
          ),
          QuizQuestion(
            id: 'save_invest_q5',
            question:
                'A balanced approach after emergency fund often allocates?',
            options: [
              'All to savings account',
              'Some to equity + some to debt',
              'Only to cash at home',
            ],
            correctAnswer: 1,
            explanation:
                'Diversifying between equity and debt optimizes risk-adjusted returns.',
            funComment: 'Allocator extraordinaire! Balanced brilliance! ⚖️',
          ),
        ],
      ),
      LearningTopic(
        id: 'intermediate_sip_basics',
        title: 'SIP & Mutual Funds',
        description:
            'Master systematic investing and mutual funds for long-term wealth creation',
        level: SkillLevel.intermediate,
        icon: Icons.trending_up,
        estimatedTime: '30 min',
        tags: ['Investment', 'SIP', 'Wealth'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_sip',
            type: ContentBlockType.intro,
            title: 'SIP: The Millionaire Maker for Common People',
            content:
                'SIP (Systematic Investment Plan) is like a monthly gym membership for your money - small, regular efforts that compound into extraordinary results. It\'s the democratization of wealth creation, allowing anyone to invest in the same funds that billionaires use. Through SIP, you can own shares of India\'s top companies like Reliance, TCS, and HDFC Bank, even with just ₹500 per month.',
          ),
          ContentBlock(
            id: 'visual_compounding_magic',
            type: ContentBlockType.visual,
            title: 'The Magic of Compounding Through SIP',
            content: 'How small investments grow into life-changing wealth',
            keyPoints: [
              '₹1,000/month for 20 years = ₹24L invested → ₹99L at 12% returns (historical equity average)',
              '₹5,000/month for 15 years = ₹9L invested → ₹25L at 12% returns',
              '₹10,000/month for 25 years = ₹30L invested → ₹3.7 crores at 12% returns',
              'Starting early advantage: 5 years earlier can double final corpus due to compounding',
              'Rupee Cost Averaging: Automatic - buy more units when NAV low, fewer when high',
              'Real example: Nifty 50 SIP started in 2010 gave 14.5% annual returns till 2024',
            ],
          ),
          ContentBlock(
            id: 'calculator_sip_advanced',
            type: ContentBlockType.calculator,
            title: 'Advanced SIP Calculator',
            content: 'Calculate your wealth creation potential with SIP',
            data: {
              'type': 'sip_calculator',
              'fields': [
                'monthly_amount',
                'years',
                'expected_return',
                'annual_increase',
              ],
              'formula': 'compound_interest_with_increases',
            },
          ),
          ContentBlock(
            id: 'flashcard_mutual_fund_types',
            type: ContentBlockType.flashcard,
            title: 'Types of Mutual Funds for SIP',
            content: 'Choose the right fund type for your goals',
            keyPoints: [
              'LARGE CAP FUNDS: Low volatility, 10-12% returns, blue-chip companies (Reliance, TCS, HDFC)',
              'MID CAP FUNDS: Moderate volatility, 12-15% potential returns, growing companies',
              'SMALL CAP FUNDS: High volatility, 15-18% potential returns, emerging companies',
              'INDEX FUNDS: Low cost (0.1-0.5% expense ratio), track Nifty 50/Sensex, market returns',
              'SECTORAL FUNDS: Specific sectors (IT, Pharma, Banking), higher risk-reward',
              'ELSS FUNDS: Tax-saving + growth, 3-year lock-in, 12-15% historical returns',
              'HYBRID FUNDS: 60-70% equity + 30-40% debt, balanced approach, 8-12% returns',
            ],
          ),
          ContentBlock(
            id: 'case_study_neha_success',
            type: ContentBlockType.caseStudy,
            title: 'Neha\'s SIP Success Story',
            content:
                'Neha, 25, software engineer earning ₹50,000/month:\n\n🎯 GOAL: House down payment (₹25L) in 15 years\n💰 SIP STRATEGY: Started ₹5,000/month, increased by 10% annually\n📈 FUND SELECTION: \n• 60% Large Cap Index Fund (Nifty 50) - steady growth\n• 40% Mid Cap Active Fund - higher growth potential\n⏱️ DISCIPLINE: Never paused SIP during 2020 crash, 2022 volatility\n\n🏆 ACTUAL RESULTS after 15 years:\n• Total invested: ₹15.8 lakhs (step-up SIPs)\n• Market returns: 13.2% CAGR (2009-2024 actual)\n• Final corpus: ₹42.3 lakhs\n• Used ₹25L for house down payment\n• Remaining ₹17.3L continued for retirement\n\n💡 KEY INSIGHTS:\n• 2020 COVID crash: Continued SIPs, bought more units at lower NAV\n• 2022 market fall: Stayed invested, recovered strongly in 2023-24\n• Annual step-ups: Salary increased, SIP increased proportionally\n• Diversification: Large cap stability + mid cap growth = optimal mix',
          ),
          ContentBlock(
            id: 'tip_sip_success',
            type: ContentBlockType.tip,
            title: 'SIP Success Strategies',
            content: 'How to maximize your SIP returns',
            keyPoints: [
              'Start immediately: "Time in market beats timing the market" - even in volatile times',
              'Systematic increase: Step up SIPs by 10-15% annually as salary grows',
              'Stay disciplined: Continue SIPs during market crashes - buy more units at lower prices',
              'Diversify intelligently: 2-3 funds across large cap, mid cap, international',
              'Review annually: Check fund performance against benchmark, switch poor performers',
              'Ignore noise: Media panic, market predictions - focus on long-term goals',
              'Emergency fund first: Build 6-month expenses before aggressive SIP investing',
              'Tax efficiency: Use ELSS for Section 80C benefit while building wealth',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'sip_q1',
            question: 'What does SIP stand for?',
            options: [
              'Systematic Investment Plan',
              'Simple Interest Plan',
              'Strategic Investment Portfolio',
            ],
            correctAnswer: 0,
            explanation:
                'SIP stands for Systematic Investment Plan - a method of investing fixed amounts regularly.',
            funComment:
                'Investment ace! You\'re building wealth systematically! 📈',
          ),
          QuizQuestion(
            id: 'sip_q2',
            question: 'What is the main advantage of SIP?',
            options: [
              'Guaranteed returns',
              'Rupee cost averaging',
              'No market risk',
            ],
            correctAnswer: 1,
            explanation:
                'SIP provides rupee cost averaging - you buy more units when prices are low and fewer when high.',
            funComment: 'SIP genius! You understand the averaging benefit! ⚖️',
          ),
          QuizQuestion(
            id: 'sip_q3',
            question: 'Increasing SIP yearly with salary is called?',
            options: ['Step-up SIP', 'Static SIP', 'Random SIP'],
            correctAnswer: 0,
            explanation:
                'A step-up SIP increases contribution annually to accelerate wealth.',
            funComment: 'Growth hacker! Compounding booster! 📈',
          ),
          QuizQuestion(
            id: 'sip_q4',
            question: 'NAV refers to?',
            options: [
              'Net Asset Value per unit of a mutual fund',
              'National Asset Verification',
              'Net Annual Variation',
            ],
            correctAnswer: 0,
            explanation: 'NAV is the per-unit value of a mutual fund scheme.',
            funComment: 'Fund fundamentals mastered! 🧠',
          ),
          QuizQuestion(
            id: 'sip_q5',
            question: 'ELSS funds have a lock-in of?',
            options: ['1 year', '3 years', '5 years'],
            correctAnswer: 1,
            explanation:
                'Equity Linked Savings Schemes have a 3-year lock-in period.',
            funComment: 'Tax-saving tactician! Lock-in accepted! 🔒',
          ),
        ],
      ),
    ];
  }

  static List<LearningTopic> getAdvancedTopics() {
    return [
      LearningTopic(
        id: 'advanced_salary_breakup',
        title: 'Salary Breakup Analysis',
        description:
            'Understanding your complete salary structure: Basic, HRA, PF, Gratuity, and more',
        level: SkillLevel.advanced,
        icon: Icons.account_balance_wallet,
        estimatedTime: '28 min',
        tags: ['Salary', 'Benefits', 'Professional'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_salary_structure',
            type: ContentBlockType.intro,
            title: 'Decoding Your Salary: Beyond the CTC',
            content:
                'Your salary is not just one number - it\'s a complex structure designed to optimize both your taxes and your employer\'s costs. Understanding each component helps you negotiate better, plan taxes effectively, and maximize your take-home pay. Many professionals lose thousands of rupees annually simply because they don\'t understand their salary structure. Let\'s decode every component and make you a salary negotiation expert.',
          ),
          ContentBlock(
            id: 'visual_salary_components',
            type: ContentBlockType.visual,
            title: 'Complete Salary Structure Breakdown',
            content: 'Understanding every component of your salary package',
            keyPoints: [
              'BASIC SALARY (40-50% of CTC): Foundation for PF, gratuity, bonus calculations, fully taxable',
              'HRA (40-50% of Basic): House Rent Allowance, tax-exempt if paying rent (conditions apply)',
              'SPECIAL ALLOWANCE: Balancing component to reach CTC, fully taxable, no specific purpose',
              'PROVIDENT FUND (12% each): Employee + Employer contribution, retirement corpus building',
              'GRATUITY (4.81% of Basic): Payable after 5 years of service, tax-free up to ₹20L',
              'MEDICAL ALLOWANCE: Up to ₹15,000/year tax-free if medical bills submitted',
              'PROFESSIONAL TAX: State-wise deduction (₹200/month in Maharashtra, varies by state)',
              'BONUS: Statutory bonus (8.33% of basic, min ₹7,000), performance bonus separate',
            ],
          ),
          ContentBlock(
            id: 'flashcard_tax_implications',
            type: ContentBlockType.flashcard,
            title: 'Tax Implications of Each Component',
            content:
                'How different salary components affect your tax liability',
            keyPoints: [
              'BASIC + SPECIAL ALLOWANCE: Fully taxable as per income tax slabs',
              'HRA EXEMPTION: Minimum of (Actual HRA received, Actual rent - 10% of basic, 50% of basic in metros/40% in non-metros)',
              'PF EMPLOYEE CONTRIBUTION: 12% of basic, tax deductible under Section 80C (up to ₹1.5L)',
              'PF EMPLOYER CONTRIBUTION: 12% of basic, tax-free benefit (interest currently 8.25%)',
              'MEDICAL ALLOWANCE: ₹15,000 annually tax-free if medical bills submitted',
              'GRATUITY: Tax-free up to ₹20 lakhs lifetime, calculated as 15 days salary × years of service',
              'PROFESSIONAL TAX: Deducted by employer, can be claimed as deduction under salary income',
              'STANDARD DEDUCTION: ₹50,000 automatically available to all salaried employees',
            ],
          ),
          ContentBlock(
            id: 'calculator_salary_optimization',
            type: ContentBlockType.calculator,
            title: 'Salary Structure Optimizer',
            content: 'Optimize your salary structure for maximum tax savings',
            data: {
              'type': 'salary_optimizer',
              'fields': ['ctc', 'city_type', 'rent_paid'],
              'components': [
                'basic',
                'hra',
                'special_allowance',
                'pf',
                'gratuity',
              ],
            },
          ),
          ContentBlock(
            id: 'case_study_salary_negotiation',
            type: ContentBlockType.caseStudy,
            title: 'Arjun\'s Smart Salary Negotiation',
            content:
                'How Arjun optimized his ₹12L CTC to save ₹65,000 annually in taxes:\n\n🎯 ORIGINAL OFFER (₹12L CTC):\n• Basic: ₹4.8L | HRA: ₹1.92L | Special: ₹4.6L | PF: ₹57.6K | Gratuity: ₹23K\n• Professional Tax: ₹2.4K | Insurance: ₹5K\n• Taxable Income: ₹6.52L (no HRA benefit as living with parents)\n• Tax liability: ₹65,000 annually\n\n🧠 ARJUN\'S OPTIMIZED STRUCTURE:\n• Basic: ₹6L (increased) | HRA: ₹2.4L | Special: ₹2.92L\n• Same PF & Gratuity calculations on higher basic\n• Negotiated: Medical allowance ₹15K, Fuel allowance ₹21K, Mobile allowance ₹6K\n• Started paying ₹20K rent to claim HRA exemption\n\n🏆 RESULTS:\n• HRA exemption: ₹1.68L (₹20K rent × 12 - 10% of basic)\n• Additional allowances: ₹42K tax-free\n• New taxable income: ₹4.84L\n• New tax liability: ₹0 (below ₹5L limit + Section 87A rebate)\n• Annual tax savings: ₹65,000\n• Net benefit: ₹2.6L rent paid but ₹3.25L total savings!\n\nKey insight: Higher basic = Better HRA exemption + higher PF corpus',
          ),
          ContentBlock(
            id: 'tip_salary_optimization',
            type: ContentBlockType.tip,
            title: 'Salary Optimization Strategies',
            content: 'How to structure your salary for maximum benefit',
            keyPoints: [
              'Optimize basic salary: Higher basic = higher HRA exemption + PF contribution',
              'HRA strategy: If paying rent, structure for maximum exemption (metro: 50% of basic)',
              'Utilize allowances: Medical (₹15K), fuel, mobile, LTA tax-free up to specified limits',
              'Flexible benefits: Negotiate meal coupons, gym membership, laptop allowance',
              'City allowance: Non-metros get 40% HRA vs 50% in metros for tax exemption',
              'Professional tax optimization: Varies by state, factor into net salary calculations',
              'Annual salary review: Restructure based on rent changes, life events, tax regime choice',
              'Long-term view: Higher basic increases gratuity, PF corpus for retirement',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'salary_q1',
            question:
                'What percentage of basic salary is typically allocated to HRA?',
            options: ['20-30%', '40-50%', '60-70%'],
            correctAnswer: 1,
            explanation:
                'HRA is typically 40-50% of basic salary to maximize tax exemption potential.',
            funComment:
                'Salary structure expert! You understand the components! 💼',
          ),
          QuizQuestion(
            id: 'salary_q2',
            question: 'How much medical allowance is tax-free annually?',
            options: ['₹10,000', '₹15,000', '₹20,000'],
            correctAnswer: 1,
            explanation:
                '₹15,000 medical allowance is tax-free annually if supported by medical bills.',
            funComment: 'Tax-smart professional! You know your allowances! 🏥',
          ),
          QuizQuestion(
            id: 'salary_q3',
            question: 'Employer PF contribution (statutory) is typically?',
            options: ['8% of basic', '10% of basic', '12% of basic'],
            correctAnswer: 2,
            explanation:
                'Employer normally contributes 12% of basic pay to EPF.',
            funComment: 'Retirement ready! PF power! 🏦',
          ),
          QuizQuestion(
            id: 'salary_q4',
            question: 'Gratuity becomes payable after continuous service of?',
            options: ['2 years', '5 years', '10 years'],
            correctAnswer: 1,
            explanation:
                'Gratuity eligibility arises after 5 years continuous service (some exceptions).',
            funComment: 'Long-haul learner! You know tenure rules! ⏳',
          ),
          QuizQuestion(
            id: 'salary_q5',
            question: 'Section that gives rebate making ≤₹5L income tax-free?',
            options: ['87A', '80D', '24B'],
            correctAnswer: 0,
            explanation:
                'Section 87A provides rebate eliminating tax up to specified income threshold.',
            funComment: 'Rebate ranger! Net pay maximizer! 🛡️',
          ),
        ],
      ),
      LearningTopic(
        id: 'advanced_tax_planning',
        title: 'Advanced Tax Planning',
        description:
            'Master tax-saving strategies, exemptions, and wealth building through legal tax optimization',
        level: SkillLevel.advanced,
        icon: Icons.account_balance,
        estimatedTime: '32 min',
        tags: ['Tax Planning', 'Investments', 'Strategies'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_tax_planning',
            type: ContentBlockType.intro,
            title: 'Strategic Tax Management for Wealth Creation',
            content:
                'Advanced tax planning is the art of legally optimizing your tax burden while simultaneously building long-term wealth. It\'s not about avoiding taxes - it\'s about structuring your finances so intelligently that you pay the minimum tax required by law while maximizing your investment portfolio. Every rupee saved in taxes is a rupee that can compound for your future. Master tax planning combines legal compliance, investment wisdom, and strategic thinking.',
          ),
          ContentBlock(
            id: 'visual_80c_comprehensive',
            type: ContentBlockType.visual,
            title: 'Complete Section 80C Deductions Guide (₹1.5 Lakh Limit)',
            content: 'Maximize your ₹1.5 lakh deduction through smart choices',
            keyPoints: [
              'ELSS Mutual Funds: 3-year lock-in, 12-15% potential returns, tax-saving + wealth creation',
              'PPF: 15-year lock-in, 7.1% current rate (tax-free), government-guaranteed safety',
              'EPF: Automatic deduction, 8.25% current rate, employer matching contribution',
              'NSC: 5-year lock-in, 6.8% current rate, post-office/bank security',
              'Tax-saving FDs: 5-year lock-in, 6-7% returns, bank guarantee but taxable interest',
              'Term Insurance: Premium qualifies, provides life cover + tax benefit',
              'Home Loan Principal: EMI principal component counts toward 80C limit',
            ],
          ),
          ContentBlock(
            id: 'flashcard_all_deductions',
            type: ContentBlockType.flashcard,
            title: 'Complete Tax Deductions Menu (Beyond 80C)',
            content: 'All major tax-saving sections for maximum optimization',
            keyPoints: [
              'Section 80C: ₹1.5L - ELSS, PPF, life insurance, home loan principal, NSC',
              'Section 80D: ₹25K-₹75K - Health insurance (self ₹25K + parents ₹50K if senior citizens)',
              'Section 80CCD(1B): ₹50K - Additional NPS investment beyond 80C limit',
              'Section 80G: 50%-100% - Donations to PM Cares, Chief Minister Relief Fund, approved NGOs',
              'Section 24B: ₹2L - Home loan interest deduction (self-occupied property)',
              'Section 80E: No limit - Education loan interest (full amount deductible)',
              'HRA Exemption: Least of (Actual HRA, 50% of basic salary, Actual rent - 10% of basic)',
              'Section 87A: ₹12,500 rebate if total income ≤ ₹5L (effectively makes ₹5L tax-free)',
            ],
          ),
          ContentBlock(
            id: 'case_study_comprehensive_planning',
            type: ContentBlockType.caseStudy,
            title: 'Priya\'s Master Tax Planning Strategy',
            content:
                'How Priya (₹15L income) reduced tax from ₹1,87,500 to just ₹20,000 annually:\n\n💰 INCOME: ₹15,00,000 (Initial tax liability: ₹1,87,500 in New Regime)\n\n🛡️ STRATEGIC TAX PLANNING:\n• Section 80C: ₹1,50,000 (₹1L ELSS + ₹50K PPF for retirement)\n• Section 80D: ₹75,000 (₹25K self + ₹50K parents health insurance - both are senior citizens)\n• Section 80CCD(1B): ₹50,000 (Additional NPS investment for retirement)\n• HRA Optimization: ₹1,80,000 exemption (restructured salary, pays ₹30K monthly rent)\n• Home Loan Interest: ₹2,00,000 (bought apartment strategically for tax + investment)\n• Education Loan Interest: ₹80,000 (MBA loan still ongoing)\n\n🧮 CALCULATION:\n• Total Deductions: ₹6,35,000\n• Taxable Income: ₹8,65,000 (₹15L - ₹6.35L)\n• Tax on ₹8.65L: ₹20,000 (Old Regime)\n• Section 87A Rebate: Not applicable (income > ₹5L)\n\n🏆 FINAL RESULT:\n• Annual Tax Saved: ₹1,67,500\n• Effective Tax Rate: 1.33% (vs 12.5% without planning)\n• Bonus: All investments building ₹50L+ retirement corpus!',
          ),
          ContentBlock(
            id: 'tip_regime_comparison',
            type: ContentBlockType.tip,
            title: 'New vs Old Tax Regime: Strategic Decision Making',
            content: 'How to choose the optimal tax regime annually',
            keyPoints: [
              'NEW REGIME BETTER IF: Total deductions < ₹2.5L annually or minimal investments',
              'OLD REGIME BETTER IF: High deductions (₹3L+), HRA benefit, home loan, health insurance',
              'Calculate both regimes: Use Income Tax Department calculator or CA consultation',
              'Annual flexibility: Can switch regime every financial year in ITR filing',
              'Future planning: Consider life stage changes (marriage, home purchase, children)',
              'Salary restructuring: Optimize HRA, medical allowances for maximum old regime benefit',
              'Investment impact: Old regime encourages long-term investments (ELSS, PPF, NPS)',
              'Professional advice: Consult CA for complex cases (business income, capital gains)',
            ],
          ),
          ContentBlock(
            id: 'calculator_comprehensive_tax',
            type: ContentBlockType.calculator,
            title: 'Comprehensive Tax Planning Calculator',
            content: 'Calculate optimal tax strategy across both regimes',
            data: {
              'type': 'comprehensive_tax_calculator',
              'fields': [
                'income',
                'hra_received',
                'rent_paid',
                'investments_80c',
                'health_insurance',
                'home_loan_interest',
              ],
              'regimes': ['old', 'new'],
              'output': ['tax_liability', 'take_home', 'regime_recommendation'],
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'advanced_tax_q1',
            question: 'What is the maximum deduction under Section 80C?',
            options: ['₹1 lakh', '₹1.5 lakh', '₹2 lakh'],
            correctAnswer: 1,
            explanation:
                'Section 80C allows maximum deduction of ₹1.5 lakh per financial year.',
            funComment:
                'Tax planning pro! You\'re optimizing like a champion! 🎖️',
          ),
          QuizQuestion(
            id: 'advanced_tax_q2',
            question: 'Which regime is better if you have ₹3L deductions?',
            options: [
              'Always new regime',
              'Always old regime',
              'Depends on income level',
            ],
            correctAnswer: 2,
            explanation:
                'The better regime depends on your income level and total deductions. Calculate both to decide.',
            funComment: 'Strategic tax planner! You understand complexity! 🧠',
          ),
          QuizQuestion(
            id: 'advanced_tax_q3',
            question:
                'Additional NPS contribution deduction (over 80C) under 80CCD(1B) is?',
            options: ['₹25,000', '₹50,000', '₹1,00,000'],
            correctAnswer: 1,
            explanation:
                'Section 80CCD(1B) allows additional ₹50,000 deduction for NPS investments.',
            funComment: 'Retirement strategist! Layered savings! 🪜',
          ),
          QuizQuestion(
            id: 'advanced_tax_q4',
            question:
                'Health insurance deduction for self + senior citizen parents max is?',
            options: ['₹25K', '₹50K', '₹75K'],
            correctAnswer: 2,
            explanation:
                '₹25K self + ₹50K senior citizen parents = ₹75K under Section 80D.',
            funComment: 'Health shield hero! Optimized cover! 🏥',
          ),
          QuizQuestion(
            id: 'advanced_tax_q5',
            question:
                'Home loan interest deduction (self-occupied) limit under Section 24B?',
            options: ['₹1,00,000', '₹1,50,000', '₹2,00,000'],
            correctAnswer: 2,
            explanation:
                'Section 24B allows up to ₹2,00,000 interest deduction for self-occupied property.',
            funComment: 'Housing hero! You know the cap! 🏠',
          ),
        ],
      ),
      LearningTopic(
        id: 'advanced_stock_market',
        title: 'Stock Market Fundamentals',
        description: 'Understanding equity markets and investment strategies',
        level: SkillLevel.advanced,
        icon: Icons.show_chart,
        estimatedTime: '30 min',
        tags: ['Stocks', 'Equity', 'Markets'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_stock_market',
            type: ContentBlockType.intro,
            title: 'Participating in Business Growth',
            content:
                'The stock market allows you to own pieces of successful companies. When companies grow and profit, you benefit as a shareholder through price appreciation and dividends.',
          ),
          ContentBlock(
            id: 'visual_stock_basics',
            type: ContentBlockType.visual,
            title: 'Stock Market Basics',
            content: 'Understanding how stock markets work',
            keyPoints: [
              'Shares: Ownership pieces of companies',
              'BSE/NSE: Indian stock exchanges where trading happens',
              'Demat Account: Digital locker for your shares',
              'Broker: Intermediary who executes your trades',
              'Dividends: Company profits shared with shareholders',
            ],
          ),
          ContentBlock(
            id: 'tip_investment_strategies',
            type: ContentBlockType.tip,
            title: 'Smart Investment Approaches',
            content: 'Proven strategies for stock market success',
            keyPoints: [
              'Diversification: Don\'t put all eggs in one basket',
              'Long-term thinking: Hold quality stocks for years',
              'Regular investing: SIP in equity mutual funds',
              'Research before investing: Understand the business',
              'Risk management: Only invest what you can afford to lose',
            ],
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'stock_q1',
            question: 'What is a Demat account?',
            options: [
              'A bank savings account',
              'Digital storage for shares and securities',
              'A type of mutual fund',
              'A trading platform',
            ],
            correctAnswer: 1,
            explanation:
                'A Demat account is a digital repository where your shares and securities are stored electronically.',
            funComment:
                'Market maven! You\'re ready to invest intelligently! 🚀',
          ),
          QuizQuestion(
            id: 'stock_q2',
            question: 'NSE & BSE are?',
            options: [
              'Mutual funds',
              'Stock exchanges',
              'Insurance companies',
              'Government bond issuers',
            ],
            correctAnswer: 1,
            explanation:
                'NSE (National Stock Exchange) and BSE (Bombay Stock Exchange) are India\'s main stock exchanges.',
            funComment: 'Exchange explorer! You know the platforms! 🏛️',
          ),
          QuizQuestion(
            id: 'stock_q3',
            question: 'Which index tracks 50 large Indian companies?',
            options: ['Nifty 50', 'Sensex 500', 'Dow Jones India'],
            correctAnswer: 0,
            explanation:
                'Nifty 50 represents 50 major companies across sectors.',
            funComment: 'Index intellect! Broad market grasp! 📊',
          ),
          QuizQuestion(
            id: 'stock_q4',
            question: 'SEBI stands for?',
            options: [
              'Securities and Exchange Board of India',
              'Stock and Equity Banking Institution',
              'Securitized Bond Exchange of India',
            ],
            correctAnswer: 0,
            explanation: 'SEBI regulates securities markets in India.',
            funComment: 'Regulatory ranger! Compliance ready! ✅',
          ),
          QuizQuestion(
            id: 'stock_q5',
            question:
                'Long-term holding tax benefit for equity gains applies after holding period of?',
            options: ['>12 months', '>3 months', '>36 months'],
            correctAnswer: 0,
            explanation:
                'Equity shares become long-term capital assets after 12 months in India.',
            funComment: 'Tax-aware trader! Holding pays! ⏳',
          ),
        ],
      ),
      LearningTopic(
        id: 'advanced_insurance_planning',
        title: 'Insurance & Risk Management',
        description: 'Comprehensive guide to life and health insurance',
        level: SkillLevel.advanced,
        icon: Icons.security,
        estimatedTime: '20 min',
        tags: ['Insurance', 'Risk', 'Protection'],
        contentBlocks: [
          ContentBlock(
            id: 'intro_insurance',
            type: ContentBlockType.intro,
            title: 'Protecting Your Financial Future',
            content:
                'Insurance is your financial safety net. It protects you and your family from unexpected events that could derail your financial goals.',
          ),
          ContentBlock(
            id: 'visual_insurance_types',
            type: ContentBlockType.visual,
            title: 'Types of Insurance',
            content: 'Essential insurance coverage for financial security',
            keyPoints: [
              'Term Life: High coverage, low premium, pure protection',
              'Health Insurance: Medical expenses coverage',
              'Disability Insurance: Income protection if unable to work',
              'Property Insurance: Home and asset protection',
              'Avoid: ULIPs and endowment plans (poor returns)',
            ],
          ),
          ContentBlock(
            id: 'calculator_insurance',
            type: ContentBlockType.calculator,
            title: 'Life Insurance Calculator',
            content: 'Calculate your ideal life insurance coverage',
            data: {
              'type': 'insurance_calculator',
              'fields': [
                'annual_income',
                'family_members',
                'existing_savings',
                'loans',
              ],
              'formula': 'human_life_value',
            },
          ),
        ],
        quiz: [
          QuizQuestion(
            id: 'insurance_q1',
            question: 'What is the ideal life insurance coverage amount?',
            options: [
              '5 times annual income',
              '10 times annual income',
              '15 times annual income',
              '20 times annual income',
            ],
            correctAnswer: 1,
            explanation:
                'Financial experts recommend life insurance coverage of 10-15 times your annual income.',
            funComment:
                'Protection planner! You\'re securing your family\'s future! 🛡️',
          ),
          QuizQuestion(
            id: 'insurance_q2',
            question:
                'Which policy type offers pure risk cover at lowest cost?',
            options: [
              'Term insurance',
              'Endowment plan',
              'Money-back plan',
              'ULIP',
            ],
            correctAnswer: 0,
            explanation:
                'Term insurance provides high coverage for minimal premium without investment component.',
            funComment: 'Protection purist! Cost-effective choice! 🛡️',
          ),
          QuizQuestion(
            id: 'insurance_q3',
            question:
                'Health insurance deduction (self + non-senior parents) under 80D max is?',
            options: ['₹25K', '₹50K', '₹75K'],
            correctAnswer: 1,
            explanation:
                '₹25K self + ₹25K parents (non-senior) = ₹50K maximum.',
            funComment: 'Healthcare hedger! Smart tax saving! 🏥',
          ),
          QuizQuestion(
            id: 'insurance_q4',
            question: 'Riders on term policies add?',
            options: [
              'Additional benefits like critical illness cover',
              'Guaranteed double returns',
              'No extra premium ever',
            ],
            correctAnswer: 0,
            explanation:
                'Riders extend protection (critical illness, accidental death) for extra premium.',
            funComment: 'Customization champ! Enhanced cover! 🧩',
          ),
          QuizQuestion(
            id: 'insurance_q5',
            question: 'Primary goal of life insurance is?',
            options: [
              'Speculative stock profit',
              'Income replacement for dependents',
              'Maximize credit card limit',
            ],
            correctAnswer: 1,
            explanation:
                'Life insurance replaces income for dependents if the insured passes away.',
            funComment: 'Family guardian! Purpose understood! 👨‍👩‍👧‍👦',
          ),
        ],
      ),
    ];
  }
}
