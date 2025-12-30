const express = require('express');
const cors = require('cors');
const babel = require('@babel/core');
const app = express();

app.use(cors());
app.use(express.json({ limit: '10mb' }));

// Endpoint to transpile and return executable code
app.post('/compile', async (req, res) => {
  const { code } = req.body;

  if (!code) {
    return res.status(400).json({ error: 'No code provided' });
  }

  try {
    // Wrap user code in a component factory
    const wrappedCode = `
      (function(React, ReactNative) {
        const {
          View, Text, StyleSheet, TouchableOpacity,
          ScrollView, Image, TextInput, FlatList,
          SafeAreaView, ActivityIndicator, Alert,
          Dimensions, Platform, Animated
        } = ReactNative;

        const { useState, useEffect, useCallback, useMemo, useRef } = React;

        ${code}

        return typeof App !== 'undefined' ? App : (() => null);
      })
    `;

    // Transpile JSX to JavaScript
    const result = await babel.transformAsync(wrappedCode, {
      presets: [
        ['@babel/preset-react', { runtime: 'classic' }],
        ['@babel/preset-env', { targets: { ios: '12' } }]
      ],
      filename: 'dynamic.jsx',
    });

    res.json({
      success: true,
      transpiledCode: result.code,
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      error: error.message,
      location: error.loc,
    });
  }
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Bundler server running on http://localhost:${PORT}`);
  console.log(`For iOS simulator, use http://localhost:${PORT}`);
  console.log(`For physical device, use http://<your-ip>:${PORT}`);
});
