# Dynamic React Native Renderer

An iOS app that dynamically loads and renders React Native code at runtime.

## Prerequisites

- Xcode 15+
- Node.js 18+
- CocoaPods
- iOS Simulator or physical device (iOS 15+)

## Setup

### 1. Install RN Runtime Dependencies

```bash
cd rn-runtime
npm install
```

### 2. Install Bundler Server Dependencies

```bash
cd bundler-server
npm install
```

### 3. Install iOS Dependencies

```bash
cd ios-host-app
pod install
```

### 4. Start the Services

Terminal 1 - Metro Bundler:

```bash
cd rn-runtime
npm start
```

Terminal 2 - Compilation Server:

```bash
cd bundler-server
npm start
```

Terminal 3 - Run iOS App:

```bash
cd ios-host-app
open DynamicRNRenderer.xcworkspace
# Then build and run in Xcode (Cmd+R)
```

## Usage

1. Wait for the app to show "Ready" status
2. Edit the React Native code in the editor
3. Tap "Run" to compile and render
4. The preview pane shows your component in real-time

## Example Code to Try

### Animated Box

```jsx
const App = () => {
  const animation = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.loop(
      Animated.sequence([
        Animated.timing(animation, {
          toValue: 1,
          duration: 1000,
          useNativeDriver: true,
        }),
        Animated.timing(animation, {
          toValue: 0,
          duration: 1000,
          useNativeDriver: true,
        }),
      ])
    ).start();
  }, []);

  const scale = animation.interpolate({
    inputRange: [0, 1],
    outputRange: [1, 1.5],
  });

  return (
    <View style={{flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#1a1a2e'}}>
      <Animated.View
        style={{
          width: 100,
          height: 100,
          backgroundColor: '#4fc3f7',
          borderRadius: 20,
          transform: [{ scale }],
        }}
      />
    </View>
  );
};
```

### Todo List

```jsx
const App = () => {
  const [todos, setTodos] = useState([]);
  const [text, setText] = useState('');

  const addTodo = () => {
    if (text.trim()) {
      setTodos([...todos, { id: Date.now(), text, done: false }]);
      setText('');
    }
  };

  return (
    <SafeAreaView style={{flex: 1, backgroundColor: '#1a1a2e'}}>
      <View style={{padding: 20}}>
        <Text style={{fontSize: 24, color: 'white', marginBottom: 20}}>
          Todo List
        </Text>
        <View style={{flexDirection: 'row', marginBottom: 20}}>
          <TextInput
            value={text}
            onChangeText={setText}
            placeholder="Add todo..."
            placeholderTextColor="#666"
            style={{
              flex: 1,
              backgroundColor: '#2a2a3e',
              color: 'white',
              padding: 10,
              borderRadius: 8,
              marginRight: 10,
            }}
          />
          <TouchableOpacity
            onPress={addTodo}
            style={{backgroundColor: '#4fc3f7', padding: 10, borderRadius: 8}}
          >
            <Text style={{color: '#1a1a2e', fontWeight: 'bold'}}>Add</Text>
          </TouchableOpacity>
        </View>
        <FlatList
          data={todos}
          keyExtractor={item => item.id.toString()}
          renderItem={({item}) => (
            <View style={{
              backgroundColor: '#2a2a3e',
              padding: 15,
              borderRadius: 8,
              marginBottom: 10,
            }}>
              <Text style={{color: 'white'}}>{item.text}</Text>
            </View>
          )}
        />
      </View>
    </SafeAreaView>
  );
};
```

## Architecture Notes

- The iOS app uses a "brownfield" React Native integration
- Code is transpiled server-side using Babel
- The transpiled code is injected into the RN bridge via `enqueueJSCall`
- The RN runtime registers a global function to receive new components
- SwiftUI wraps the RCTRootView for seamless integration

## Project Structure

```
dynamic-rn-renderer/
├── ios-host-app/                 # Native iOS app (Swift)
│   ├── DynamicRNRenderer.xcodeproj
│   ├── DynamicRNRenderer/
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   ├── ContentView.swift     # Main SwiftUI view
│   │   ├── RNContainerView.swift # UIViewRepresentable wrapper
│   │   ├── RNBridgeManager.swift # Manages RN bridge lifecycle
│   │   └── CodeEditorView.swift  # Simple text editor for RN code
│   └── Podfile
├── rn-runtime/                   # React Native runtime package
│   ├── package.json
│   ├── metro.config.js
│   ├── index.js                  # Entry point
│   └── App.js                    # Default/fallback component
├── bundler-server/               # Express server for custom bundling
│   ├── package.json
│   └── server.js
└── README.md
```

## Troubleshooting

### Metro bundler not connecting
- Ensure Metro is running on port 8081
- For physical devices, update the bundle URL in AppDelegate.swift to use your machine's IP

### Compilation errors
- Check the bundler server logs for Babel errors
- Ensure your code defines an `App` component

### Bridge not ready
- Wait for the "Ready" indicator in the app header
- Check Xcode console for React Native initialization errors
