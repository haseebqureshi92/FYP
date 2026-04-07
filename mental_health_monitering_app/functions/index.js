// Firebase Functions API Gateway for Gemini API
const functions = require('firebase-functions');
const admin = require('firebase-admin');
const express = require('express');
const cors = require('cors');
const axios = require('axios');

// Initialize Firebase Admin
admin.initializeApp();

// Create Express app
const app = express();

// Enable CORS for all origins
app.use(cors({ origin: true }));

// Middleware to parse JSON
app.use(express.json());

// Gemini API Configuration
const GEMINI_API_KEY = functions.config().gemini.api_key || process.env.GEMINI_API_KEY;
const GEMINI_BASE_URL = 'https://generativelanguage.googleapis.com/v1';

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'MindMate API Gateway'
  });
});

// Gemini API Proxy Endpoint
app.post('/gemini/generate-content', async (req, res) => {
  try {
    const { prompt, model = 'models/gemini-pro' } = req.body;
    
    if (!prompt) {
      return res.status(400).json({
        success: false,
        error: 'Prompt is required'
      });
    }

    if (!GEMINI_API_KEY) {
      console.error('Gemini API key not configured');
      return res.status(500).json({
        success: false,
        error: 'API key not configured'
      });
    }

    // Prepare request to Gemini API
    const geminiRequest = {
      contents: [
        {
          parts: [
            {
              text: prompt
            }
          ]
        }
      ],
      generationConfig: {
        temperature: 0.7,
        maxOutputTokens: 1024,
        topP: 0.8,
        topK: 40
      },
      safetySettings: [
        {
          category: 'HARM_CATEGORY_HARASSMENT',
          threshold: 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          category: 'HARM_CATEGORY_HATE_SPEECH',
          threshold: 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          category: 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
          threshold: 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          category: 'HARM_CATEGORY_DANGEROUS_CONTENT',
          threshold: 'BLOCK_MEDIUM_AND_ABOVE'
        }
      ]
    };

    // Make request to Gemini API
    const response = await axios.post(
      `${GEMINI_BASE_URL}/${model}:generateContent?key=${GEMINI_API_KEY}`,
      geminiRequest,
      {
        headers: {
          'Content-Type': 'application/json'
        },
        timeout: 30000 // 30 second timeout
      }
    );

    // Return successful response
    res.status(200).json({
      success: true,
      response: response.data,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Gemini API Error:', error.response?.data || error.message);
    
    res.status(error.response?.status || 500).json({
      success: false,
      error: error.response?.data?.error?.message || error.message,
      statusCode: error.response?.status,
      timestamp: new Date().toISOString()
    });
  }
});

// Emotion Analysis Endpoint
app.post('/gemini/analyze-emotions', async (req, res) => {
  try {
    const { text } = req.body;
    
    if (!text) {
      return res.status(400).json({
        success: false,
        error: 'Text is required for emotion analysis'
      });
    }

    const emotionPrompt = `
You are MindMate Pro, an advanced AI mental health companion. Analyze the emotions expressed in this text: "${text}"

Respond in JSON format with the following structure:
{
  "primary_emotion": "detected emotion",
  "intensity": number between 1-10,
  "confidence": number between 1-10,
  "secondary_emotions": ["array of emotions"],
  "triggers": ["identified triggers"],
  "recommendations": ["supportive suggestions"]
}`;

    const response = await axios.post(
      `${GEMINI_BASE_URL}/models/gemini-pro:generateContent?key=${GEMINI_API_KEY}`,
      {
        contents: [{ parts: [{ text: emotionPrompt }] }],
        generationConfig: {
          temperature: 0.3,
          maxOutputTokens: 512,
          responseMimeType: "application/json"
        }
      }
    );

    res.status(200).json({
      success: true,
      data: response.data,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Emotion Analysis Error:', error);
    res.status(500).json({
      success: false,
      error: error.message,
      timestamp: new Date().toISOString()
    });
  }
});

// Stress Analysis Endpoint
app.post('/gemini/analyze-stress', async (req, res) => {
  try {
    const { text } = req.body;
    
    if (!text) {
      return res.status(400).json({
        success: false,
        error: 'Text is required for stress analysis'
      });
    }

    const stressPrompt = `
You are MindMate Pro, an advanced AI mental health companion. Analyze the stress levels and patterns in this text: "${text}"

Respond in JSON format with the following structure:
{
  "stress_level": number between 1-10,
  "confidence": number between 1-10,
  "triggers": ["stress triggers identified"],
  "management_strategies": ["evidence-based recommendations"],
  "warning_signs": ["potential concerns"]
}`;

    const response = await axios.post(
      `${GEMINI_BASE_URL}/models/gemini-pro:generateContent?key=${GEMINI_API_KEY}`,
      {
        contents: [{ parts: [{ text: stressPrompt }] }],
        generationConfig: {
          temperature: 0.3,
          maxOutputTokens: 512,
          responseMimeType: "application/json"
        }
      }
    );

    res.status(200).json({
      success: true,
      data: response.data,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Stress Analysis Error:', error);
    res.status(500).json({
      success: false,
      error: error.message,
      timestamp: new Date().toISOString()
    });
  }
});

// Rate limiting middleware
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: {
    success: false,
    error: 'Too many requests, please try again later.'
  }
});

app.use(limiter);

// Export the Express app as a Firebase Function
exports.api = functions.https.onRequest(app);

// Individual function exports for specific endpoints
exports.healthCheck = functions.https.onRequest((req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'MindMate API Gateway',
    timestamp: new Date().toISOString()
  });
});

exports.geminiProxy = functions.https.onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }
  
  try {
    const { prompt } = req.body;
    
    if (!prompt) {
      return res.status(400).json({ error: 'Prompt required' });
    }
    
    const response = await axios.post(
      `${GEMINI_BASE_URL}/models/gemini-pro:generateContent?key=${GEMINI_API_KEY}`,
      {
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.7,
          maxOutputTokens: 1024
        }
      }
    );
    
    res.status(200).json(response.data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});