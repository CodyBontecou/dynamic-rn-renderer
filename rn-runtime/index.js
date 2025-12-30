import { AppRegistry } from 'react-native';
import App from './App';

// Register the main app component
AppRegistry.registerComponent('DynamicRNRenderer', () => App);

// Also expose a way to register dynamic components
global.registerDynamicComponent = (Component) => {
  AppRegistry.registerComponent('DynamicRNRenderer', () => Component);
};
