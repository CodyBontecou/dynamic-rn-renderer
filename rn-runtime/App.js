import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  SafeAreaView,
  ActivityIndicator,
} from 'react-native';

// This is the default component shown before any dynamic code loads
const App = () => {
  const [dynamicComponent, setDynamicComponent] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    // Listen for dynamic component updates from native side
    global.updateDynamicComponent = (ComponentCode) => {
      try {
        // The native side will inject pre-evaluated component
        setDynamicComponent(() => ComponentCode);
        setError(null);
      } catch (e) {
        setError(e.message);
      }
    };

    return () => {
      global.updateDynamicComponent = null;
    };
  }, []);

  if (error) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.errorContainer}>
          <Text style={styles.errorTitle}>Error</Text>
          <Text style={styles.errorText}>{error}</Text>
        </View>
      </SafeAreaView>
    );
  }

  if (dynamicComponent) {
    const DynamicComp = dynamicComponent;
    return <DynamicComp />;
  }

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.placeholder}>
        <ActivityIndicator size="large" color="#007AFF" />
        <Text style={styles.placeholderText}>
          Waiting for React Native code...
        </Text>
        <Text style={styles.hint}>
          Enter code in the editor and tap "Run"
        </Text>
      </View>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#1a1a2e',
  },
  placeholder: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 20,
  },
  placeholderText: {
    color: '#ffffff',
    fontSize: 18,
    marginTop: 20,
    textAlign: 'center',
  },
  hint: {
    color: '#888',
    fontSize: 14,
    marginTop: 10,
  },
  errorContainer: {
    flex: 1,
    justifyContent: 'center',
    padding: 20,
    backgroundColor: '#2d1f1f',
  },
  errorTitle: {
    color: '#ff6b6b',
    fontSize: 20,
    fontWeight: 'bold',
    marginBottom: 10,
  },
  errorText: {
    color: '#ffaaaa',
    fontSize: 14,
    fontFamily: 'Menlo',
  },
});

export default App;
