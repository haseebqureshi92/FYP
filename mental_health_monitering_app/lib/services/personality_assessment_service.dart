import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mental_health_app/services/custom_ai_service.dart';

class PersonalityAssessmentService {
  // Big Five Personality Traits: Openness, Conscientiousness, Extraversion, Agreeableness, Neuroticism (OCEAN)
  static const int totalQuestions = 100;
  
  // Define the questions for the 100-question personality assessment
  static List<Map<String, dynamic>> getPersonalityQuestions() {
    return [
      // Openness Questions (20 questions)
      {
        'id': 1,
        'question': 'I am curious about many different things.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 2,
        'question': 'I get bored easily and need change in my life.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 3,
        'question': 'I enjoy thinking about philosophical problems.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 4,
        'question': 'I like to explore new ideas and concepts.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 5,
        'question': 'I prefer familiar routines to new experiences.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 6,
        'question': 'I am interested in abstract concepts.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 7,
        'question': 'I enjoy artistic activities.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 8,
        'question': 'I prefer traditional methods over innovative ones.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 9,
        'question': 'I like to experiment with new things.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 10,
        'question': 'I find beauty in unusual things.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 11,
        'question': 'I enjoy discussing complex ideas.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 12,
        'question': 'I prefer conventional thinking.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 13,
        'question': 'I like to think about the future.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 14,
        'question': 'I enjoy learning new things.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 15,
        'question': 'I prefer predictable situations.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 16,
        'question': 'I appreciate creative expressions.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 17,
        'question': 'I like to challenge traditional beliefs.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 18,
        'question': 'I prefer practical over theoretical approaches.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 19,
        'question': 'I enjoy variety in my daily activities.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 20,
        'question': 'I find it easy to imagine different scenarios.',
        'dimension': 'openness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      
      // Conscientiousness Questions (20 questions)
      {
        'id': 21,
        'question': 'I am always prepared for my daily activities.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 22,
        'question': 'I leave my belongings around carelessly.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 23,
        'question': 'I pay attention to details.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 24,
        'question': 'I make plans and stick to them.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 25,
        'question': 'I am not very good at following a schedule.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 26,
        'question': 'I complete tasks on time.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 27,
        'question': 'I am not very organized in my daily life.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 28,
        'question': 'I work hard to achieve my goals.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 29,
        'question': 'I am not very disciplined.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 30,
        'question': 'I am careful about my daily responsibilities.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 31,
        'question': 'I often procrastinate important tasks.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 32,
        'question': 'I set high standards for myself.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 33,
        'question': 'I am not very persistent when facing difficulties.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 34,
        'question': 'I am efficient in managing my time.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 35,
        'question': 'I often forget to do what I should do.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 36,
        'question': 'I am thorough in my work.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 37,
        'question': 'I am not very ambitious in my goals.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 38,
        'question': 'I am reliable in fulfilling my obligations.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 39,
        'question': 'I often make careless mistakes.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 40,
        'question': 'I am persistent in achieving my objectives.',
        'dimension': 'conscientiousness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      
      // Extraversion Questions (20 questions)
      {
        'id': 41,
        'question': 'I am the life of the party.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 42,
        'question': 'I feel comfortable around people.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 43,
        'question': 'I am quiet around strangers.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 44,
        'question': 'I enjoy being the center of attention.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 45,
        'question': 'I prefer to be alone rather than with others.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 46,
        'question': 'I talk to a lot of different people at parties.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 47,
        'question': 'I don\'t mind being the center of attention.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 48,
        'question': 'I am not really interested in others.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 49,
        'question': 'I enjoy meeting new people.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 50,
        'question': 'I am not talkative.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 51,
        'question': 'I am full of energy.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 52,
        'question': 'I keep in the background.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 53,
        'question': 'I start conversations easily.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 54,
        'question': 'I have little to say.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 55,
        'question': 'I am interested in people.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 56,
        'question': 'I don\'t like to draw attention to myself.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 57,
        'question': 'I am energetic in social situations.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 58,
        'question': 'I avoid social gatherings.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 59,
        'question': 'I am assertive in group settings.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 60,
        'question': 'I prefer small groups to large gatherings.',
        'dimension': 'extraversion',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      
      // Agreeableness Questions (20 questions)
      {
        'id': 61,
        'question': 'I feel others\' emotions deeply.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 62,
        'question': 'I am not interested in other people\'s problems.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 63,
        'question': 'I make people feel comfortable.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 64,
        'question': 'I am not really interested in others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 65,
        'question': 'I sympathize with others\' feelings.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 66,
        'question': 'I insult people easily.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 67,
        'question': 'I am not interested in discussing others\' problems.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 68,
        'question': 'I have a soft heart.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 69,
        'question': 'I am not easily bothered by others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 70,
        'question': 'I feel little concern for others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 71,
        'question': 'I am considerate of others\' feelings.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 72,
        'question': 'I am not interested in other people\'s lives.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 73,
        'question': 'I am courteous to others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 74,
        'question': 'I am not interested in other people\'s problems.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 75,
        'question': 'I trust others easily.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 76,
        'question': 'I am not interested in helping others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 77,
        'question': 'I am kind to almost everyone.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 78,
        'question': 'I am not interested in others\' problems.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 79,
        'question': 'I am helpful and unselfish with others.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 80,
        'question': 'I am not interested in others\' well-being.',
        'dimension': 'agreeableness',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      
      // Neuroticism Questions (20 questions)
      {
        'id': 81,
        'question': 'I get stressed out easily.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 82,
        'question': 'I am relaxed most of the time.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 83,
        'question': 'I worry about things frequently.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 84,
        'question': 'I am not easily disturbed by events.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 85,
        'question': 'I get upset easily.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 86,
        'question': 'I am not easily bothered by things.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 87,
        'question': 'I get angry easily.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 88,
        'question': 'I am not easily frustrated.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 89,
        'question': 'I often feel blue.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 90,
        'question': 'I am not easily upset by things.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 91,
        'question': 'I am easily nervous.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 92,
        'question': 'I am not easily worried.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 93,
        'question': 'I am easily agitated.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 94,
        'question': 'I am not easily disturbed.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 95,
        'question': 'I am often in a bad mood.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 96,
        'question': 'I am not easily stressed.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 97,
        'question': 'I am often worried.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 98,
        'question': 'I am not easily disturbed by others.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
      {
        'id': 99,
        'question': 'I am easily irritated.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': false
      },
      {
        'id': 100,
        'question': 'I am not easily upset.',
        'dimension': 'neuroticism',
        'options': ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
        'reverse': true
      },
    ];
  }
  
  // Calculate personality scores based on responses using our custom AI model
  Future<Map<String, dynamic>> calculatePersonalityScores(List<Map<String, dynamic>> responses) async {
    // Use our custom AI service to analyze personality
    final customAI = CustomAIService();
    return await customAI.analyzePersonalityCustom(responses);
  }
  
  // Save personality assessment results to Firestore
  static Future<void> savePersonalityAssessment(String userId, Map<String, dynamic> results) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('personality_assessments')
          .add({
        'results': results,
        'timestamp': FieldValue.serverTimestamp(),
        'totalQuestions': totalQuestions,
      });
    } catch (e) {
      rethrow;
    }
  }
  
  // Get personality assessment history for a user
  static Future<List<Map<String, dynamic>>> getPersonalityAssessmentHistory(String userId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('personality_assessments')
          .orderBy('timestamp', descending: true)
          .get();
      
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'results': data['results'],
          'timestamp': data['timestamp'],
          'totalQuestions': data['totalQuestions'],
        };
      }).toList();
    } catch (e) {
      // Log error for debugging purposes but avoid print in production
      rethrow;
    }
  }
  
  // Generate personalized insights based on personality results
  static String generatePersonalityInsights(Map<String, dynamic> results) {
    final openness = results['openness'] as double? ?? 50;
    final conscientiousness = results['conscientiousness'] as double? ?? 50;
    final extraversion = results['extraversion'] as double? ?? 50;
    final agreeableness = results['agreeableness'] as double? ?? 50;
    final neuroticism = results['neuroticism'] as double? ?? 50;
    
    final insights = <String>[];
    
    // Openness insights
    if (openness > 60) {
      insights.add('You have high openness to experience, which means you are imaginative, creative, and curious. You enjoy novelty and variety.');
    } else if (openness < 40) {
      insights.add('You have low openness to experience, which means you prefer familiar routines and conventional thinking. You value practicality.');
    }
    
    // Conscientiousness insights
    if (conscientiousness > 60) {
      insights.add('You have high conscientiousness, which means you are organized, disciplined, and goal-oriented. You pay attention to details.');
    } else if (conscientiousness < 40) {
      insights.add('You have low conscientiousness, which means you prefer flexibility and spontaneity. You may be less structured in your approach.');
    }
    
    // Extraversion insights
    if (extraversion > 60) {
      insights.add('You have high extraversion, which means you are outgoing, energetic, and enjoy social interactions. You gain energy from being around others.');
    } else if (extraversion < 40) {
      insights.add('You have low extraversion (introversion), which means you prefer solitude or small groups. You recharge by spending time alone.');
    }
    
    // Agreeableness insights
    if (agreeableness > 60) {
      insights.add('You have high agreeableness, which means you are cooperative, trusting, and compassionate. You value harmony in relationships.');
    } else if (agreeableness < 40) {
      insights.add('You have low agreeableness, which means you are more competitive and skeptical. You prioritize your own interests.');
    }
    
    // Neuroticism insights
    if (neuroticism > 60) {
      insights.add('You have high neuroticism, which means you experience emotional instability and may be prone to stress, anxiety, or mood swings.');
    } else if (neuroticism < 40) {
      insights.add('You have low neuroticism, which means you are emotionally stable and resilient. You handle stress well and maintain calm under pressure.');
    }
    
    // Recommendations based on personality
    final recommendations = <String>[];
    
    if (openness > 60) {
      recommendations.add('Try new activities and explore creative outlets to leverage your openness.');
    }
    
    if (conscientiousness > 60) {
      recommendations.add('Use your organizational skills to set and achieve meaningful goals.');
    }
    
    if (extraversion > 60) {
      recommendations.add('Engage in social activities and collaborative projects to fulfill your social needs.');
    }
    
    if (agreeableness > 60) {
      recommendations.add('Consider careers or activities that involve helping others and building relationships.');
    }
    
    if (neuroticism > 60) {
      recommendations.add('Practice stress management techniques like meditation, deep breathing, or regular exercise.');
    }
    
    final insightString = StringBuffer();
    insightString.write('Your Personality Insights:\n\n');
    insightString.write(insights.join('\n\n'));
    insightString.write('\n\nRecommendations:\n');
    insightString.write(recommendations.join('\n'));
    
    return insightString.toString();
  }
}