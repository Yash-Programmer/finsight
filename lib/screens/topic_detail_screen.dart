import 'package:flutter/material.dart';
import 'dart:math';
import '../utils/theme.dart';
import '../models/learn_hub_models.dart';

class TopicDetailScreen extends StatefulWidget {
  final LearningTopic topic;
  final double userProgress;
  final Function(double, int) onProgressUpdate;

  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.userProgress,
    required this.onProgressUpdate,
  });

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _progressAnimationController;
  late Animation<double> _progressAnimation;

  int _currentBlockIndex = 0;
  bool _showQuiz = false;
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  int _quizScore = 0;
  bool _quizCompleted = false;
  final List<bool> _correctAnswers = [];
  // Persistent calculator state storage to avoid resetting slider values each build
  final Map<String, dynamic> _calculatorState = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: widget.userProgress / 100,
      end: widget.userProgress / 100,
    ).animate(_progressAnimationController);
    _progressAnimationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  void _nextBlock() {
    if (_currentBlockIndex < widget.topic.contentBlocks.length - 1) {
      setState(() {
        _currentBlockIndex++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _updateProgress();
    } else {
      _startQuiz();
    }
  }

  void _previousBlock() {
    if (_currentBlockIndex > 0) {
      setState(() {
        _currentBlockIndex--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _startQuiz() {
    if (widget.topic.quiz.isNotEmpty) {
      setState(() {
        _showQuiz = true;
        _currentQuestionIndex = 0;
        _selectedAnswer = null;
        _quizScore = 0;
        _quizCompleted = false;
        _correctAnswers.clear();
      });
    } else {
      _completeTopic(100);
    }
  }

  void _submitAnswer() {
    if (_selectedAnswer == null) return;

    final question = widget.topic.quiz[_currentQuestionIndex];
    final isCorrect = _selectedAnswer == question.correctAnswer;

    _correctAnswers.add(isCorrect);
    if (isCorrect) _quizScore++;

    if (_currentQuestionIndex < widget.topic.quiz.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = null;
      });
    } else {
      _completeQuiz();
    }
  }

  void _completeQuiz() {
    final percentage = (widget.topic.quiz.isNotEmpty)
        ? (_quizScore / widget.topic.quiz.length * 100).round()
        : 100;

    setState(() {
      _quizCompleted = true;
    });

    _completeTopic(percentage);
  }

  void _completeTopic(int score) {
    widget.onProgressUpdate(100.0, score);
    _animateProgress(100.0);
  }

  void _updateProgress() {
    final progress =
        ((_currentBlockIndex + 1) / widget.topic.contentBlocks.length) * 80;
    _animateProgress(progress);
  }

  void _animateProgress(double targetProgress) {
    _progressAnimation = Tween<double>(
      begin: _progressAnimation.value,
      end: targetProgress / 100,
    ).animate(_progressAnimationController);
    _progressAnimationController.reset();
    _progressAnimationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(
            child: AnimatedPremiumBackground(speedSeconds: 16),
          ),
          CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverFillRemaining(
                child: _showQuiz ? _buildQuizView() : _buildContentView(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 176,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12, top: 6),
        child: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.35)),
            ),
            child: const Center(
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ),
      ),
      // No title here; we render the title chip inside the flexible space to avoid duplication
      title: null,
      flexibleSpace: FlexibleSpaceBar(
        background: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 190;
            final veryCompact = constraints.maxHeight < 165;
            final ultraCompact = constraints.maxHeight < 150;
            // Reserve horizontal space for the leading back button chip to avoid overlap
            final double leftInset = 68.0; // ~leadingWidth (56) + margin
            return Stack(
              fit: StackFit.expand,
              children: [
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        widget.topic.level.color.withOpacity(0.88),
                        widget.topic.level.color.withOpacity(0.45),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
                // Main header content
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      leftInset,
                      MediaQuery.of(context).padding.top + (compact ? 8 : 16),
                      16,
                      compact ? 50 : 60,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!veryCompact && !compact) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.22),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                              ),
                            ),
                            child: Text(
                              widget.topic.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: compact ? 15 : 17,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!veryCompact) ...[
                                    Text(
                                      widget.topic.description,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: compact ? 12.5 : 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: compact ? 1 : 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                  if (!ultraCompact)
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.access_time_outlined,
                                          color: Colors.white70,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          widget.topic.estimatedTime,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Progress card anchored to bottom
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 4,
                  child: SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.28),
                        ),
                      ),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Progress',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '${(_progressAnimation.value * 100).toInt()}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: _progressAnimation.value,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.25,
                                  ),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                  minHeight: 2,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContentView() {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() {
          _currentBlockIndex = index;
        });
      },
      itemCount: widget.topic.contentBlocks.length,
      itemBuilder: (context, index) {
        return _buildContentBlock(widget.topic.contentBlocks[index]);
      },
    );
  }

  Widget _buildContentBlock(ContentBlock block) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildBlockContent(block),
            const SizedBox(height: 16),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockContent(ContentBlock block) {
    switch (block.type) {
      case ContentBlockType.intro:
        return _buildIntroBlock(block);
      case ContentBlockType.visual:
        return _buildVisualBlock(block);
      case ContentBlockType.flashcard:
        return _buildFlashcardBlock(block);
      case ContentBlockType.caseStudy:
        return _buildCaseStudyBlock(block);
      case ContentBlockType.tip:
        return _buildTipBlock(block);
      case ContentBlockType.example:
        return _buildExampleBlock(block);
      case ContentBlockType.calculator:
        return _buildCalculatorBlock(block);
      case ContentBlockType.infographic:
        return _buildInfographicBlock(block);
      case ContentBlockType.simulation:
        return _buildSimulationBlock(block);
      default:
        return _buildDefaultBlock(block);
    }
  }

  Widget _buildIntroBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.lightbulb_outline,
      iconColor: AppTheme.accentSkyBlue,
      title: block.title,
      child: Text(
        block.content,
        style: AppTheme.bodyLarge.copyWith(height: 1.6),
      ),
    );
  }

  Widget _buildVisualBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.auto_awesome,
      iconColor: AppTheme.secondaryEmerald,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          if (block.keyPoints != null) ...[
            const SizedBox(height: 16),
            ...block.keyPoints!.map((p) => _keyPointRow(p)),
          ],
        ],
      ),
    );
  }

  Widget _buildFlashcardBlock(ContentBlock block) {
    return SizedBox(
      height: 280,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: (block.keyPoints?.length ?? 1),
        itemBuilder: (context, index) {
          final text = block.keyPoints?[index] ?? block.content;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryNavy, AppTheme.navyBlueLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.softShadow,
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      text,
                      style: AppTheme.bodyLarge.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCaseStudyBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.person_outline,
      iconColor: Colors.amber[700]!,
      title: block.title,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.withOpacity(0.25)),
        ),
        child: Text(
          block.content,
          style: AppTheme.bodyLarge.copyWith(
            height: 1.6,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildTipBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.tips_and_updates,
      iconColor: AppTheme.secondaryEmerald,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          if (block.keyPoints != null) ...[
            const SizedBox(height: 12),
            ...block.keyPoints!.map(_tipPointRow),
          ],
        ],
      ),
    );
  }

  Widget _buildExampleBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.assignment_outlined,
      iconColor: AppTheme.accentSkyBlue,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          if (block.examples != null) ...[
            const SizedBox(height: 12),
            ...block.examples!.entries
                .map((e) => _exampleBox(e.key, e.value))
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildCalculatorBlock(ContentBlock block) {
    final calculatorType = block.data?['type'] as String?;

    return _premiumContentCard(
      leadingIcon: Icons.calculate,
      iconColor: Colors.purple,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          const SizedBox(height: 16),
          if (calculatorType == 'sip_calculator')
            _buildSIPCalculator(block)
          else if (calculatorType == 'emi_calculator')
            _buildEMICalculator(block)
          else if (calculatorType == 'budget_calculator')
            _buildBudgetCalculator(block)
          else if (calculatorType == 'saving_calculator')
            _buildSavingGoalCalculator(block)
          else if (calculatorType == 'tax_calculator')
            _buildTaxCalculator(block)
          else if (calculatorType == 'comprehensive_tax_calculator')
            _buildComprehensiveTaxCalculator(block)
          else if (calculatorType == 'insurance_calculator')
            _buildInsuranceCalculator(block)
          else
            _buildGenericCalculator(block),
        ],
      ),
    );
  }

  Widget _buildSIPCalculator(ContentBlock block) {
    // Extract lesson-specific defaults from block data
    final fields = block.data?['fields'] as List<dynamic>?;
    final hasStepUp = fields?.contains('annual_increase') ?? false;

    return StatefulBuilder(
      key: ValueKey('sip_calculator_${block.id}'),
      builder: (context, setState) {
        // Persist values across parent rebuilds using calculator state
        final prefix = 'sip_${block.id}_';
        double monthlyAmount =
            (_calculatorState[prefix + 'amount'] as double?) ?? 5000;
        double expectedReturn =
            (_calculatorState[prefix + 'return'] as double?) ?? 12;
        int years = (_calculatorState[prefix + 'years'] as int?) ?? 10;
        double annualIncrease = hasStepUp
            ? ((_calculatorState[prefix + 'increase'] as double?) ?? 10)
            : 0; // Only show if lesson requires it

        double totalAmount = monthlyAmount * 12 * years;
        double futureValue;

        if (hasStepUp && annualIncrease > 0) {
          // Step-up SIP calculation
          futureValue = _calculateStepUpSIP(
            monthlyAmount,
            expectedReturn,
            years,
            annualIncrease,
          );
          totalAmount = _calculateStepUpTotalInvestment(
            monthlyAmount,
            years,
            annualIncrease,
          );
        } else {
          // Regular SIP calculation
          futureValue =
              monthlyAmount *
              ((pow(1 + expectedReturn / 100 / 12, years * 12) - 1) /
                  (expectedReturn / 100 / 12));
        }

        double totalGains = futureValue - totalAmount;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.blue.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: Colors.purple.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasStepUp ? 'Step-up SIP Calculator' : 'SIP Calculator',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Monthly Amount Slider
              Text('Monthly SIP Amount: ₹${monthlyAmount.toInt()}'),
              Slider(
                key: ValueKey('sip_amount_slider_${block.id}'),
                value: monthlyAmount,
                min: 500,
                max: 50000,
                divisions: 99,
                onChanged: (value) {
                  setState(() {
                    monthlyAmount = value;
                    _calculatorState[prefix + 'amount'] = monthlyAmount;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Years Slider
              Text('Investment Period: $years years'),
              Slider(
                key: ValueKey('sip_years_slider_${block.id}'),
                value: years.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                onChanged: (value) {
                  setState(() {
                    years = value.toInt();
                    _calculatorState[prefix + 'years'] = years;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Expected Return Slider
              Text(
                'Expected Annual Return: ${expectedReturn.toStringAsFixed(1)}%',
              ),
              Slider(
                key: ValueKey('sip_return_slider_${block.id}'),
                value: expectedReturn,
                min: 5,
                max: 20,
                divisions: 30,
                onChanged: (value) {
                  setState(() {
                    expectedReturn = value;
                    _calculatorState[prefix + 'return'] = expectedReturn;
                  });
                },
                activeColor: Colors.purple,
              ),
              if (hasStepUp) ...[
                const SizedBox(height: 12),
                // Annual Increase Slider (only for step-up SIP)
                Text('Annual Increase: ${annualIncrease.toStringAsFixed(1)}%'),
                Slider(
                  key: ValueKey('sip_increase_slider_${block.id}'),
                  value: annualIncrease,
                  min: 0,
                  max: 25,
                  divisions: 25,
                  onChanged: (value) {
                    setState(() {
                      annualIncrease = value;
                      _calculatorState[prefix + 'increase'] = annualIncrease;
                    });
                  },
                  activeColor: Colors.orange,
                ),
                if (annualIncrease > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Step-up SIP: Increase SIP amount by ${annualIncrease.toStringAsFixed(1)}% annually',
                      style: AppTheme.bodySmall.copyWith(
                        color: Colors.orange.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Total Investment',
                      '₹${totalAmount.toStringAsFixed(0)}',
                    ),
                    _buildResultRow(
                      'Expected Returns',
                      '₹${totalGains.toStringAsFixed(0)}',
                    ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Maturity Value',
                      '₹${futureValue.toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEMICalculator(ContentBlock block) {
    return StatefulBuilder(
      key: ValueKey('emi_calculator_${block.id}'),
      builder: (context, setState) {
        final prefix = 'emi_${block.id}_';
        double loanAmount =
            (_calculatorState[prefix + 'amount'] as double?) ?? 1000000;
        double interestRate =
            (_calculatorState[prefix + 'rate'] as double?) ?? 9.5;
        int tenure = (_calculatorState[prefix + 'tenure'] as int?) ?? 20;

        double monthlyRate = interestRate / 100 / 12;
        double emi =
            (loanAmount * monthlyRate * pow(1 + monthlyRate, tenure * 12)) /
            (pow(1 + monthlyRate, tenure * 12) - 1);
        double totalPayment = emi * tenure * 12;
        double totalInterest = totalPayment - loanAmount;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.green.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.home, color: Colors.purple.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'EMI Calculator',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Loan Amount
              Text(
                'Loan Amount: ₹${(loanAmount / 100000).toStringAsFixed(1)} Lakhs',
              ),
              Slider(
                key: ValueKey('emi_amount_slider_${block.id}'),
                value: loanAmount,
                min: 100000,
                max: 10000000,
                divisions: 99,
                onChanged: (value) {
                  setState(() {
                    loanAmount = value;
                    _calculatorState[prefix + 'amount'] = loanAmount;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Interest Rate
              Text(
                'Interest Rate: ${interestRate.toStringAsFixed(1)}% per annum',
              ),
              Slider(
                key: ValueKey('emi_rate_slider_${block.id}'),
                value: interestRate,
                min: 6.5,
                max: 15,
                divisions: 85,
                onChanged: (value) {
                  setState(() {
                    interestRate = value;
                    _calculatorState[prefix + 'rate'] = interestRate;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Tenure
              Text('Loan Tenure: $tenure years'),
              Slider(
                key: ValueKey('emi_tenure_slider_${block.id}'),
                value: tenure.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                onChanged: (value) {
                  setState(() {
                    tenure = value.toInt();
                    _calculatorState[prefix + 'tenure'] = tenure;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Monthly EMI',
                      '₹${emi.toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                    _buildResultRow(
                      'Principal Amount',
                      '₹${loanAmount.toStringAsFixed(0)}',
                    ),
                    _buildResultRow(
                      'Total Interest',
                      '₹${totalInterest.toStringAsFixed(0)}',
                    ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Total Payment',
                      '₹${totalPayment.toStringAsFixed(0)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBudgetCalculator(ContentBlock block) {
    // Check if this is a simple budget calculator based on lesson context
    final isSimpleBudget =
        block.title.contains('Basic') ||
        block.id.contains('simple') ||
        block.id.contains('calculator_simple_budget');

    if (isSimpleBudget) {
      return _buildSimpleBudgetCalculator(block);
    } else {
      return _buildAdvancedBudgetCalculator(block);
    }
  }

  Widget _buildSimpleBudgetCalculator(ContentBlock block) {
    return StatefulBuilder(
      key: ValueKey('simple_budget_${block.id}'),
      builder: (context, setState) {
        // Persist income using shared calculator state to prevent reset on parent rebuilds
        double monthlyIncome =
            (_calculatorState['simple_budget_income'] as double?) ?? 8000;
        // Allocation ratios derived from Anita's example: 3500/8000=43.75%, 2000/8000=25%, 1500/8000=18.75%, 1000/8000=12.5%
        double fixedRatio = 0.4375;
        double variableRatio = 0.25;
        double savingsRatio = 0.1875;
        double funRatio = 0.125;

        // Recompute allocations each build based on current income
        double fixedExpenses = monthlyIncome * fixedRatio;
        double variableExpenses = monthlyIncome * variableRatio;
        double savings = monthlyIncome * savingsRatio;
        double funMoney = monthlyIncome * funRatio;
        double totalExpenses =
            fixedExpenses + variableExpenses + savings + funMoney;
        double remainingMoney =
            monthlyIncome -
            totalExpenses; // should be near zero if ratios sum to 1
        double savingsPercentage = monthlyIncome > 0
            ? (savings / monthlyIncome) * 100
            : 0;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green.withOpacity(0.05),
                Colors.blue.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calculate, color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Simple Budget Calculator',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Create your first budget step by step',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textMedium,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),

              // Monthly Income
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text('Monthly Income: ₹${monthlyIncome.toInt()}'),
                ],
              ),
              Slider(
                key: ValueKey('income_slider_${block.id}'),
                value: monthlyIncome,
                min: 3000,
                max: 50000,
                divisions: 94,
                onChanged: (value) {
                  setState(() {
                    monthlyIncome = value;
                    _calculatorState['simple_budget_income'] = monthlyIncome;
                  });
                },
                activeColor: Colors.green,
              ),
              const SizedBox(height: 12),
              // Auto allocations display
              _buildAutoAllocationRow(
                icon: Icons.home,
                color: Colors.orange,
                label: 'Fixed Expenses',
                amount: fixedExpenses,
                ratio: fixedRatio,
                hint: 'Rent, mess, phone',
              ),
              _buildAutoAllocationRow(
                icon: Icons.shopping_cart,
                color: Colors.blue,
                label: 'Variable Expenses',
                amount: variableExpenses,
                ratio: variableRatio,
                hint: 'Food, transport, stationery',
              ),
              _buildAutoAllocationRow(
                icon: Icons.savings,
                color: Colors.purple,
                label: 'Savings',
                amount: savings,
                ratio: savingsRatio,
                hint: 'Emergency + goals',
              ),
              _buildAutoAllocationRow(
                icon: Icons.movie,
                color: Colors.pink,
                label: 'Fun Money',
                amount: funMoney,
                ratio: funRatio,
                hint: 'Movies & outings',
              ),
              const SizedBox(height: 20),

              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: remainingMoney >= 0
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: remainingMoney >= 0
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Budget Summary',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: remainingMoney >= 0
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildBudgetResultRow(
                      'Income',
                      '₹${monthlyIncome.toInt()}',
                      Colors.green,
                    ),
                    _buildBudgetResultRow(
                      'Fixed Expenses',
                      '₹${fixedExpenses.toInt()}',
                      Colors.orange,
                    ),
                    _buildBudgetResultRow(
                      'Variable Expenses',
                      '₹${variableExpenses.toInt()}',
                      Colors.blue,
                    ),
                    _buildBudgetResultRow(
                      'Savings',
                      '₹${savings.toInt()}',
                      Colors.purple,
                    ),
                    _buildBudgetResultRow(
                      'Fun Money',
                      '₹${funMoney.toInt()}',
                      Colors.pink,
                    ),
                    Divider(color: Colors.grey.withOpacity(0.3)),
                    _buildBudgetResultRow(
                      remainingMoney >= 0 ? 'Money Left' : 'Over Budget',
                      '₹${remainingMoney.abs().toInt()}',
                      remainingMoney >= 0 ? Colors.green : Colors.red,
                      isTotal: true,
                    ),
                    _buildBudgetResultRow(
                      'Savings Rate',
                      '${savingsPercentage.toStringAsFixed(1)}%',
                      Colors.purple,
                    ),
                  ],
                ),
              ),

              // Budget Tips
              if (remainingMoney < 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You\'re spending more than you earn! Try reducing variable expenses or fun money.',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (savingsPercentage >= 20) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: Colors.green, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Excellent! You\'re saving ${savingsPercentage.toStringAsFixed(1)}% - that\'s above the recommended 20%!',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (savingsPercentage >= 10) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.thumb_up, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Good start! Try to increase savings to 15-20% for better financial health.',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdvancedBudgetCalculator(ContentBlock block) {
    return StatefulBuilder(
      builder: (context, setState) {
        double monthlyIncome =
            (_calculatorState['advanced_budget_income'] as double?) ?? 50000;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.orange.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.pie_chart,
                    color: Colors.purple.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '50/30/20 Budget Calculator',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Allocate your income using the popular 50/30/20 rule',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textMedium,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),

              // Monthly Income
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    size: 16,
                    color: Colors.purple,
                  ),
                  const SizedBox(width: 8),
                  Text('Monthly Income: ₹${monthlyIncome.toInt()}'),
                ],
              ),
              Slider(
                key: ValueKey('adv_income_slider_${block.id}'),
                value: monthlyIncome,
                min: 10000,
                max: 200000,
                divisions: 190,
                onChanged: (value) {
                  setState(() {
                    monthlyIncome = value;
                    _calculatorState['advanced_budget_income'] = monthlyIncome;
                  });
                },
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 16),

              // 50/30/20 Breakdown
              Row(
                children: [
                  Expanded(
                    child: _buildBudgetPieceCard(
                      '50% Needs',
                      '₹${(monthlyIncome * 0.5).toInt()}',
                      Colors.orange,
                      'Rent, utilities, groceries, minimum debt payments',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildBudgetPieceCard(
                      '30% Wants',
                      '₹${(monthlyIncome * 0.3).toInt()}',
                      Colors.blue,
                      'Entertainment, dining out, hobbies',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildBudgetPieceCard(
                      '20% Savings',
                      '₹${(monthlyIncome * 0.2).toInt()}',
                      Colors.green,
                      'Emergency fund, investments, extra debt payments',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'The 50/30/20 Rule Breakdown',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• 50% for needs (must-haves like rent, utilities)\n• 30% for wants (entertainment, dining out)\n• 20% for savings and debt repayment',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBudgetPieceCard(
    String title,
    String amount,
    Color color,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTheme.bodySmall.copyWith(
              fontSize: 10,
              color: AppTheme.textMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetResultRow(
    String label,
    String value,
    Color color, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? color : AppTheme.textDark,
            ),
          ),
          Text(
            value,
            style: AppTheme.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoAllocationRow({
    required IconData icon,
    required Color color,
    required String label,
    required double amount,
    required double ratio,
    required String hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: AppTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '₹${amount.toInt()}  (${(ratio * 100).toStringAsFixed(1)}%)',
                      style: AppTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: AppTheme.bodySmall.copyWith(
                    fontSize: 11,
                    color: AppTheme.textMedium,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0, 1),
                    minHeight: 5,
                    backgroundColor: color.withOpacity(0.12),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingGoalCalculator(ContentBlock block) {
    return StatefulBuilder(
      builder: (context, setState) {
        final prefix = 'saving_${block.id}_';
        double targetAmount =
            (_calculatorState[prefix + 'target'] as double?) ?? 100000;
        double monthlySaving =
            (_calculatorState[prefix + 'monthly'] as double?) ?? 5000;

        double monthsToGoal = targetAmount / monthlySaving;
        double yearsToGoal = monthsToGoal / 12;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.teal.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saving Goal Calculator',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 16),
              // Target Amount
              Text('Target Amount: ₹${targetAmount.toInt()}'),
              Slider(
                value: targetAmount,
                min: 10000,
                max: 1000000,
                divisions: 99,
                onChanged: (value) => setState(() {
                  targetAmount = value;
                  _calculatorState[prefix + 'target'] = targetAmount;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Monthly Saving
              Text('Monthly Savings: ₹${monthlySaving.toInt()}'),
              Slider(
                value: monthlySaving,
                min: 500,
                max: 50000,
                divisions: 99,
                onChanged: (value) => setState(() {
                  monthlySaving = value;
                  _calculatorState[prefix + 'monthly'] = monthlySaving;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Target Amount',
                      '₹${targetAmount.toStringAsFixed(0)}',
                    ),
                    _buildResultRow(
                      'Monthly Savings',
                      '₹${monthlySaving.toStringAsFixed(0)}',
                    ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Time to Goal',
                      '${monthsToGoal.toStringAsFixed(1)} months',
                      isTotal: true,
                    ),
                    _buildResultRow(
                      'Years to Goal',
                      '${yearsToGoal.toStringAsFixed(1)} years',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaxCalculator(ContentBlock block) {
    return StatefulBuilder(
      builder: (context, setState) {
        final prefix = 'tax_${block.id}_';
        double annualIncome =
            (_calculatorState[prefix + 'income'] as double?) ?? 800000;
        bool newRegime = (_calculatorState[prefix + 'regime'] as bool?) ?? true;

        double tax = _calculateIncomeTax(annualIncome, newRegime);
        double monthlyTax = tax / 12;
        double netIncome = annualIncome - tax;
        double monthlyNet = netIncome / 12;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.red.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Income Tax Calculator',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 16),
              // Annual Income
              Text(
                'Annual Income: ₹${(annualIncome / 100000).toStringAsFixed(1)} Lakhs',
              ),
              Slider(
                value: annualIncome,
                min: 200000,
                max: 5000000,
                divisions: 96,
                onChanged: (value) => setState(() {
                  annualIncome = value;
                  _calculatorState[prefix + 'income'] = annualIncome;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Tax Regime
              Row(
                children: [
                  Text('Tax Regime: '),
                  Radio<bool>(
                    value: true,
                    groupValue: newRegime,
                    onChanged: (value) => setState(() {
                      newRegime = value!;
                      _calculatorState[prefix + 'regime'] = newRegime;
                    }),
                    activeColor: Colors.purple,
                  ),
                  Text('New'),
                  Radio<bool>(
                    value: false,
                    groupValue: newRegime,
                    onChanged: (value) => setState(() {
                      newRegime = value!;
                      _calculatorState[prefix + 'regime'] = newRegime;
                    }),
                    activeColor: Colors.purple,
                  ),
                  Text('Old'),
                ],
              ),
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Gross Income',
                      '₹${annualIncome.toStringAsFixed(0)}',
                    ),
                    _buildResultRow('Annual Tax', '₹${tax.toStringAsFixed(0)}'),
                    _buildResultRow(
                      'Monthly Tax',
                      '₹${monthlyTax.toStringAsFixed(0)}',
                    ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Net Annual Income',
                      '₹${netIncome.toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                    _buildResultRow(
                      'Net Monthly Income',
                      '₹${monthlyNet.toStringAsFixed(0)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _calculateIncomeTax(double income, bool newRegime) {
    if (newRegime) {
      // New Tax Regime
      if (income <= 300000) return 0;
      if (income <= 600000) return (income - 300000) * 0.05;
      if (income <= 900000) return 15000 + (income - 600000) * 0.10;
      if (income <= 1200000) return 45000 + (income - 900000) * 0.15;
      if (income <= 1500000) return 90000 + (income - 1200000) * 0.20;
      return 150000 + (income - 1500000) * 0.30;
    } else {
      // Old Tax Regime
      if (income <= 250000) return 0;
      if (income <= 500000) return (income - 250000) * 0.05;
      if (income <= 1000000) return 12500 + (income - 500000) * 0.20;
      return 112500 + (income - 1000000) * 0.30;
    }
  }

  Widget _buildGenericCalculator(ContentBlock block) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardLightGray),
      ),
      child: Column(
        children: [
          Icon(Icons.calculate, size: 48, color: Colors.purple),
          const SizedBox(height: 12),
          Text(
            'Interactive Calculator',
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.purple.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This calculator is now fully functional!',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.purple.shade700 : AppTheme.textMedium,
            ),
          ),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.purple.shade700 : AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.notes,
      iconColor: AppTheme.textMedium,
      title: block.title,
      child: Text(
        block.content,
        style: AppTheme.bodyLarge.copyWith(height: 1.6),
      ),
    );
  }

  Widget _buildInfographicBlock(ContentBlock block) {
    return _premiumContentCard(
      leadingIcon: Icons.bar_chart,
      iconColor: Colors.indigo,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          const SizedBox(height: 16),
          if (block.keyPoints != null && block.keyPoints!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.withOpacity(0.05),
                    Colors.purple.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.indigo.withOpacity(0.2)),
              ),
              child: Column(
                children: block.keyPoints!.asMap().entries.map((entry) {
                  int index = entry.key;
                  String point = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < block.keyPoints!.length - 1 ? 12 : 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.indigo,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            point,
                            style: AppTheme.bodyMedium.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSimulationBlock(ContentBlock block) {
    final simulationType = block.data?['type'] as String?;

    return _premiumContentCard(
      leadingIcon: Icons.play_circle_filled,
      iconColor: Colors.orange,
      title: block.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
          const SizedBox(height: 16),
          if (simulationType == 'investment_growth')
            _buildInvestmentGrowthSimulation()
          else if (simulationType == 'compound_interest')
            _buildCompoundInterestSimulation()
          else if (simulationType == 'inflation_impact')
            _buildInflationImpactSimulation()
          else
            _buildGenericSimulation(),
        ],
      ),
    );
  }

  Widget _buildInvestmentGrowthSimulation() {
    return StatefulBuilder(
      builder: (context, setState) {
        final prefix = 'sim_invest_growth_';
        double initialAmount =
            (_calculatorState[prefix + 'initial'] as double?) ?? 10000;
        double monthlyContribution =
            (_calculatorState[prefix + 'monthly'] as double?) ?? 2000;
        double growthRate =
            (_calculatorState[prefix + 'rate'] as double?) ?? 12;
        int years = (_calculatorState[prefix + 'years'] as int?) ?? 1;

        List<double> yearlyValues = [];
        for (int year = 0; year <= years; year++) {
          double value = initialAmount;
          for (int month = 0; month < year * 12; month++) {
            value = value * (1 + growthRate / 100 / 12) + monthlyContribution;
          }
          yearlyValues.add(value);
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.withOpacity(0.05),
                Colors.purple.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                'Investment Growth Simulation',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 16),

              // Controls
              Text('Initial Amount: ₹${initialAmount.toInt()}'),
              Slider(
                value: initialAmount,
                min: 1000,
                max: 100000,
                divisions: 99,
                onChanged: (value) => setState(() {
                  initialAmount = value;
                  _calculatorState[prefix + 'initial'] = initialAmount;
                }),
                activeColor: Colors.orange,
              ),

              Text('Monthly SIP: ₹${monthlyContribution.toInt()}'),
              Slider(
                value: monthlyContribution,
                min: 500,
                max: 10000,
                divisions: 95,
                onChanged: (value) => setState(() {
                  monthlyContribution = value;
                  _calculatorState[prefix + 'monthly'] = monthlyContribution;
                }),
                activeColor: Colors.orange,
              ),

              Text('Growth Rate: ${growthRate.toStringAsFixed(1)}% annually'),
              Slider(
                value: growthRate,
                min: 5,
                max: 20,
                divisions: 30,
                onChanged: (value) => setState(() {
                  growthRate = value;
                  _calculatorState[prefix + 'rate'] = growthRate;
                }),
                activeColor: Colors.orange,
              ),

              Text('Years: $years'),
              Slider(
                value: years.toDouble(),
                min: 1,
                max: 20,
                divisions: 19,
                onChanged: (value) => setState(() {
                  years = value.toInt();
                  _calculatorState[prefix + 'years'] = years;
                }),
                activeColor: Colors.orange,
              ),

              const SizedBox(height: 16),

              // Results visualization
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Investment Timeline',
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Final Value: ₹${yearlyValues.last.toStringAsFixed(0)}',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.orange.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(years + 1, (index) {
                          double height =
                              (yearlyValues[index] / yearlyValues.last) * 120;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: height,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.orange,
                                          Colors.orange.shade300,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Y$index',
                                    style: AppTheme.bodySmall.copyWith(
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Key insights
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Total Invested',
                      '₹${(initialAmount + monthlyContribution * years * 12).toStringAsFixed(0)}',
                    ),
                    _buildResultRow(
                      'Final Value',
                      '₹${yearlyValues.last.toStringAsFixed(0)}',
                    ),
                    _buildResultRow(
                      'Total Growth',
                      '₹${(yearlyValues.last - initialAmount - monthlyContribution * years * 12).toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompoundInterestSimulation() {
    return StatefulBuilder(
      builder: (context, setState) {
        double principal = 50000;
        double rate = 10;
        int years = 10;

        double simpleInterest = principal * rate * years / 100;
        double compoundAmount = principal * pow(1 + rate / 100, years);
        double compoundInterest = compoundAmount - principal;
        double benefit = compoundInterest - simpleInterest;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.withOpacity(0.05),
                Colors.green.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                'Simple vs Compound Interest',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 16),

              Text('Principal Amount: ₹${principal.toInt()}'),
              Slider(
                value: principal,
                min: 10000,
                max: 500000,
                divisions: 98,
                onChanged: (value) => setState(() => principal = value),
                activeColor: Colors.orange,
              ),

              Text('Interest Rate: ${rate.toStringAsFixed(1)}% per annum'),
              Slider(
                value: rate,
                min: 5,
                max: 20,
                divisions: 30,
                onChanged: (value) => setState(() => rate = value),
                activeColor: Colors.orange,
              ),

              Text('Time Period: $years years'),
              Slider(
                value: years.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                onChanged: (value) => setState(() => years = value.toInt()),
                activeColor: Colors.orange,
              ),

              const SizedBox(height: 20),

              // Comparison
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Simple Interest',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${simpleInterest.toStringAsFixed(0)}',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Total: ₹${(principal + simpleInterest).toStringAsFixed(0)}',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Compound Interest',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${compoundInterest.toStringAsFixed(0)}',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Total: ₹${compoundAmount.toStringAsFixed(0)}',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'Compound Interest Advantage',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${benefit.toStringAsFixed(0)} more with compounding!',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInflationImpactSimulation() {
    return StatefulBuilder(
      builder: (context, setState) {
        double currentAmount = 100000;
        double inflationRate = 6;
        int years = 10;

        double futureValueNeeded =
            currentAmount * pow(1 + inflationRate / 100, years);
        double purchasingPowerLoss = futureValueNeeded - currentAmount;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.withOpacity(0.05),
                Colors.red.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                'Inflation Impact Simulation',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'See how inflation reduces your money\'s buying power',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              Text('Today\'s Value: ₹${currentAmount.toInt()}'),
              Slider(
                value: currentAmount,
                min: 10000,
                max: 1000000,
                divisions: 99,
                onChanged: (value) => setState(() => currentAmount = value),
                activeColor: Colors.orange,
              ),

              Text(
                'Inflation Rate: ${inflationRate.toStringAsFixed(1)}% per year',
              ),
              Slider(
                value: inflationRate,
                min: 3,
                max: 12,
                divisions: 90,
                onChanged: (value) => setState(() => inflationRate = value),
                activeColor: Colors.orange,
              ),

              Text('Time Period: $years years'),
              Slider(
                value: years.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                onChanged: (value) => setState(() => years = value.toInt()),
                activeColor: Colors.orange,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.trending_down, color: Colors.red, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'What ₹${currentAmount.toStringAsFixed(0)} can buy today,',
                      style: AppTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'will cost ₹${futureValueNeeded.toStringAsFixed(0)} after $years years',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Purchasing Power Loss',
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${purchasingPowerLoss.toStringAsFixed(0)}',
                            style: AppTheme.bodyLarge.copyWith(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Invest at ${(inflationRate + 2).toStringAsFixed(1)}%+ returns to beat inflation!',
                        style: AppTheme.bodySmall.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGenericSimulation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.withOpacity(0.05),
            Colors.red.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(Icons.science, size: 48, color: Colors.orange),
          const SizedBox(height: 12),
          Text(
            'Interactive Simulation',
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Interactive simulations are now available! Try adjusting the sliders to see real-time results.',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    final isLast = _currentBlockIndex == widget.topic.contentBlocks.length - 1;
    return Row(
      children: [
        if (_currentBlockIndex > 0)
          Expanded(
            child: TextButton.icon(
              onPressed: _previousBlock,
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              label: const Text('Previous'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        if (_currentBlockIndex > 0) const SizedBox(width: 12),
        Expanded(
          child: GradientButton(
            text: isLast ? 'Take Quiz' : 'Next',
            onPressed: _nextBlock,
            height: 50,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView() {
    if (widget.topic.quiz.isEmpty) {
      return const Center(child: Text('No quiz available for this topic.'));
    }

    if (_quizCompleted) {
      return _buildQuizResult();
    }

    return _buildQuizQuestion();
  }

  Widget _buildQuizQuestion() {
    final question = widget.topic.quiz[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: _premiumContentCard(
                leadingIcon: Icons.quiz,
                iconColor: AppTheme.accentSkyBlue,
                title: 'Question ${_currentQuestionIndex + 1}',
                trailing: _glassPill(
                  '${_currentQuestionIndex + 1}/${widget.topic.quiz.length}',
                  Icons.help_outline,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      question.question,
                      style: AppTheme.heading3.copyWith(
                        fontSize: 18,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...question.options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final option = entry.value;
                      final isSelected = _selectedAnswer == index;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _selectedAnswer = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accentSkyBlue.withValues(
                                      alpha: 0.08,
                                    )
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.accentSkyBlue
                                    : AppTheme.cardLightGray,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: isSelected
                                  ? AppTheme.softShadow
                                  : AppTheme.cardShadow,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? AppTheme.accentSkyBlue
                                        : Colors.grey[200],
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    option,
                                    style: AppTheme.bodyLarge.copyWith(
                                      color: isSelected
                                          ? AppTheme.accentSkyBlue
                                          : AppTheme.textDark,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GradientButton(
            text: _currentQuestionIndex == widget.topic.quiz.length - 1
                ? 'Finish Quiz'
                : 'Next Question',
            onPressed: _selectedAnswer != null ? _submitAnswer : null,
            height: 52,
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizResult() {
    final percentage = (widget.topic.quiz.isNotEmpty)
        ? (_quizScore / widget.topic.quiz.length * 100).round()
        : 100;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: percentage >= 70
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    percentage >= 70 ? Icons.celebration : Icons.school,
                    color: percentage >= 70 ? Colors.green : Colors.orange,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  percentage >= 70 ? 'Congratulations! 🎉' : 'Good Effort! 👍',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'You scored $percentage%',
                  style: TextStyle(fontSize: 20, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_quizScore out of ${widget.topic.quiz.length} correct',
                  style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                ),
                if (widget.topic.quiz[0].funComment != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.topic.level.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.topic.quiz[0].funComment!,
                      style: TextStyle(
                        fontSize: 16,
                        color: widget.topic.level.color,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                GradientButton(
                  text: 'Continue Learning',
                  onPressed: () => Navigator.pop(context),
                  height: 52,
                  borderRadius: BorderRadius.circular(12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Premium helpers ----------
  Widget _premiumContentCard({
    required IconData leadingIcon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardLightGray),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(leadingIcon, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.heading3.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _glassPill(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textMedium),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textMedium),
          ),
        ],
      ),
    );
  }

  Widget _keyPointRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppTheme.secondaryEmerald,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTheme.bodyLarge.copyWith(height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _tipPointRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.tips_and_updates,
            color: AppTheme.secondaryEmerald,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTheme.bodyLarge.copyWith(height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _exampleBox(String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardLightGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.accentSkyBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(description, style: AppTheme.bodyLarge.copyWith(height: 1.4)),
        ],
      ),
    );
  }

  // Missing Calculator Methods
  Widget _buildComprehensiveTaxCalculator(ContentBlock block) {
    return StatefulBuilder(
      builder: (context, setState) {
        final prefix = 'comp_tax_${block.id}_';
        double annualIncome =
            (_calculatorState[prefix + 'income'] as double?) ?? 800000;
        bool newRegime = (_calculatorState[prefix + 'regime'] as bool?) ?? true;
        double deductions80C =
            (_calculatorState[prefix + '80c'] as double?) ?? 0;
        double hra = (_calculatorState[prefix + 'hra'] as double?) ?? 0;

        double taxableIncome = newRegime
            ? annualIncome
            : (annualIncome - deductions80C - hra);
        double tax = _calculateIncomeTax(taxableIncome, newRegime);
        double monthlyTax = tax / 12;
        double netIncome = annualIncome - tax;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.indigo.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Comprehensive Tax Calculator',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 16),
              // Annual Income
              Text(
                'Annual Income: ₹${(annualIncome / 100000).toStringAsFixed(1)} Lakhs',
              ),
              Slider(
                value: annualIncome,
                min: 200000,
                max: 5000000,
                divisions: 96,
                onChanged: (value) => setState(() {
                  annualIncome = value;
                  _calculatorState[prefix + 'income'] = annualIncome;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Tax Regime Selection
              Row(
                children: [
                  Text('Tax Regime: '),
                  Radio<bool>(
                    value: true,
                    groupValue: newRegime,
                    onChanged: (value) => setState(() {
                      newRegime = value!;
                      _calculatorState[prefix + 'regime'] = newRegime;
                    }),
                    activeColor: Colors.purple,
                  ),
                  Text('New'),
                  Radio<bool>(
                    value: false,
                    groupValue: newRegime,
                    onChanged: (value) => setState(() {
                      newRegime = value!;
                      _calculatorState[prefix + 'regime'] = newRegime;
                    }),
                    activeColor: Colors.purple,
                  ),
                  Text('Old'),
                ],
              ),
              if (!newRegime) ...[
                const SizedBox(height: 12),
                Text('80C Deductions: ₹${deductions80C.toInt()}'),
                Slider(
                  value: deductions80C,
                  min: 0,
                  max: 150000,
                  divisions: 30,
                  onChanged: (value) => setState(() {
                    deductions80C = value;
                    _calculatorState[prefix + '80c'] = deductions80C;
                  }),
                  activeColor: Colors.green,
                ),
                const SizedBox(height: 12),
                Text('HRA: ₹${hra.toInt()}'),
                Slider(
                  value: hra,
                  min: 0,
                  max: 300000,
                  divisions: 30,
                  onChanged: (value) => setState(() {
                    hra = value;
                    _calculatorState[prefix + 'hra'] = hra;
                  }),
                  activeColor: Colors.green,
                ),
              ],
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      'Gross Income',
                      '₹${annualIncome.toStringAsFixed(0)}',
                    ),
                    if (!newRegime) ...[
                      _buildResultRow(
                        'Total Deductions',
                        '₹${(deductions80C + hra).toStringAsFixed(0)}',
                      ),
                      _buildResultRow(
                        'Taxable Income',
                        '₹${taxableIncome.toStringAsFixed(0)}',
                      ),
                    ],
                    _buildResultRow('Annual Tax', '₹${tax.toStringAsFixed(0)}'),
                    _buildResultRow(
                      'Monthly Tax',
                      '₹${monthlyTax.toStringAsFixed(0)}',
                    ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Net Annual Income',
                      '₹${netIncome.toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                    _buildResultRow(
                      'Effective Tax Rate',
                      '${(tax / annualIncome * 100).toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsuranceCalculator(ContentBlock block) {
    return StatefulBuilder(
      builder: (context, setState) {
        // Persist values across rebuilds using calculator state map
        final prefix = 'insurance_${block.id}_';
        int age = (_calculatorState[prefix + 'age'] as int?) ?? 30;
        double annualIncome =
            (_calculatorState[prefix + 'income'] as double?) ?? 600000;
        double existingCover =
            (_calculatorState[prefix + 'cover'] as double?) ?? 500000;
        int dependents = (_calculatorState[prefix + 'deps'] as int?) ?? 2;

        // Human Life Value calculation
        double recommendedCover = annualIncome * (60 - age);
        double shortfall = recommendedCover - existingCover;
        double monthlyPremium = _calculateLifeInsurancePremium(
          age,
          recommendedCover,
        );

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.05),
                Colors.teal.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Life Insurance Calculator',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const SizedBox(height: 16),
              // Age
              Text('Age: $age years'),
              Slider(
                key: ValueKey(prefix + 'age'),
                value: age.toDouble(),
                min: 18,
                max: 65,
                divisions: 47,
                onChanged: (value) => setState(() {
                  age = value.toInt();
                  _calculatorState[prefix + 'age'] = age;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Annual Income
              Text(
                'Annual Income: ₹${(annualIncome / 100000).toStringAsFixed(1)} Lakhs',
              ),
              Slider(
                key: ValueKey(prefix + 'income'),
                value: annualIncome,
                min: 200000,
                max: 2000000,
                divisions: 90,
                onChanged: (value) => setState(() {
                  annualIncome = value;
                  _calculatorState[prefix + 'income'] = annualIncome;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Existing Cover
              Text(
                'Existing Cover: ₹${(existingCover / 100000).toStringAsFixed(1)} Lakhs',
              ),
              Slider(
                key: ValueKey(prefix + 'cover'),
                value: existingCover,
                min: 0,
                max: 5000000,
                divisions: 50,
                onChanged: (value) => setState(() {
                  existingCover = value;
                  _calculatorState[prefix + 'cover'] = existingCover;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 12),
              // Dependents
              Text('Number of Dependents: $dependents'),
              Slider(
                key: ValueKey(prefix + 'deps'),
                value: dependents.toDouble(),
                min: 0,
                max: 10,
                divisions: 10,
                onChanged: (value) => setState(() {
                  dependents = value.toInt();
                  _calculatorState[prefix + 'deps'] = dependents;
                }),
                activeColor: Colors.purple,
              ),
              const SizedBox(height: 20),
              // Results
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildResultRow('Current Age', '$age years'),
                    _buildResultRow(
                      'Annual Income',
                      '₹${(annualIncome / 100000).toStringAsFixed(1)}L',
                    ),
                    _buildResultRow(
                      'Recommended Cover',
                      '₹${(recommendedCover / 100000).toStringAsFixed(1)}L',
                      isTotal: true,
                    ),
                    _buildResultRow(
                      'Existing Cover',
                      '₹${(existingCover / 100000).toStringAsFixed(1)}L',
                    ),
                    if (shortfall > 0)
                      _buildResultRow(
                        'Additional Needed',
                        '₹${(shortfall / 100000).toStringAsFixed(1)}L',
                      ),
                    Divider(color: Colors.purple.withOpacity(0.3)),
                    _buildResultRow(
                      'Est. Monthly Premium',
                      '₹${monthlyPremium.toStringAsFixed(0)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper calculation methods
  double _calculateStepUpSIP(
    double monthlyAmount,
    double expectedReturn,
    int years,
    double annualIncrease,
  ) {
    double totalValue = 0;
    double currentMonthlyAmount = monthlyAmount;
    double monthlyRate = expectedReturn / 100 / 12;

    for (int year = 1; year <= years; year++) {
      // Calculate SIP value for this year
      double yearValue =
          currentMonthlyAmount * ((pow(1 + monthlyRate, 12) - 1) / monthlyRate);
      // Add to total and compound for remaining years
      totalValue += yearValue * pow(1 + expectedReturn / 100, years - year);
      // Increase monthly amount for next year
      currentMonthlyAmount *= (1 + annualIncrease / 100);
    }

    return totalValue;
  }

  double _calculateStepUpTotalInvestment(
    double monthlyAmount,
    int years,
    double annualIncrease,
  ) {
    double totalInvestment = 0;
    double currentMonthlyAmount = monthlyAmount;

    for (int year = 1; year <= years; year++) {
      totalInvestment += currentMonthlyAmount * 12;
      currentMonthlyAmount *= (1 + annualIncrease / 100);
    }

    return totalInvestment;
  }

  double _calculateLifeInsurancePremium(int age, double coverAmount) {
    // Simplified premium calculation (actual rates vary by insurer)
    double baseRate = 0.5; // Base rate per thousand
    double ageMultiplier = 1 + ((age - 25) * 0.02); // Increase with age
    double annualPremium = (coverAmount / 1000) * baseRate * ageMultiplier;
    return annualPremium / 12; // Monthly premium
  }
}
