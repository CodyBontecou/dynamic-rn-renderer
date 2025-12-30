import SwiftUI

struct ContentView: View {
    @StateObject private var bridgeManager = RNBridgeManager.shared
    @State private var code: String = Self.defaultCode
    @State private var isCompiling = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Dynamic RN Renderer")
                    .font(.headline)
                    .foregroundColor(.white)

                Spacer()

                if bridgeManager.isReady {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Ready")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("Loading...")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color(red: 0.1, green: 0.1, blue: 0.15))

            // Tab selector
            Picker("View", selection: $selectedTab) {
                Text("Split").tag(0)
                Text("Code").tag(1)
                Text("Preview").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(red: 0.1, green: 0.1, blue: 0.15))

            // Content
            GeometryReader { geometry in
                switch selectedTab {
                case 0: // Split view
                    HStack(spacing: 1) {
                        editorSection
                            .frame(width: geometry.size.width * 0.5)

                        previewSection
                            .frame(width: geometry.size.width * 0.5)
                    }
                case 1: // Code only
                    editorSection
                case 2: // Preview only
                    previewSection
                default:
                    EmptyView()
                }
            }
        }
        .background(Color(red: 0.08, green: 0.08, blue: 0.12))
        .alert("Compilation Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private var editorSection: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Text("Code Editor")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Spacer()

                Button(action: { code = Self.defaultCode }) {
                    Image(systemName: "arrow.counterclockwise")
                        .foregroundColor(.gray)
                }

                Button(action: runCode) {
                    HStack {
                        if isCompiling {
                            ProgressView()
                                .scaleEffect(0.7)
                        } else {
                            Image(systemName: "play.fill")
                        }
                        Text("Run")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                }
                .disabled(!bridgeManager.isReady || isCompiling)
            }
            .padding(8)
            .background(Color(red: 0.15, green: 0.15, blue: 0.2))

            // Editor
            CodeEditorView(code: $code)
                .padding(8)
        }
    }

    private var previewSection: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Preview")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Spacer()
            }
            .padding(8)
            .background(Color(red: 0.15, green: 0.15, blue: 0.2))

            RNContainerView()
        }
    }

    private func runCode() {
        isCompiling = true

        Task {
            do {
                try await bridgeManager.compileAndRun(code: code)
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }

            await MainActor.run {
                isCompiling = false
            }
        }
    }

    static let defaultCode = """
    const App = () => {
      const [count, setCount] = useState(0);

      return (
        <SafeAreaView style={styles.container}>
          <View style={styles.content}>
            <Text style={styles.title}>
              Hello from Dynamic RN!
            </Text>
            <Text style={styles.counter}>
              Count: {count}
            </Text>
            <TouchableOpacity
              style={styles.button}
              onPress={() => setCount(c => c + 1)}
            >
              <Text style={styles.buttonText}>
                Tap Me!
              </Text>
            </TouchableOpacity>
          </View>
        </SafeAreaView>
      );
    };

    const styles = StyleSheet.create({
      container: {
        flex: 1,
        backgroundColor: '#1a1a2e',
      },
      content: {
        flex: 1,
        justifyContent: 'center',
        alignItems: 'center',
        padding: 20,
      },
      title: {
        fontSize: 24,
        fontWeight: 'bold',
        color: '#ffffff',
        marginBottom: 20,
      },
      counter: {
        fontSize: 48,
        color: '#4fc3f7',
        marginBottom: 30,
      },
      button: {
        backgroundColor: '#4fc3f7',
        paddingHorizontal: 30,
        paddingVertical: 15,
        borderRadius: 25,
      },
      buttonText: {
        color: '#1a1a2e',
        fontSize: 18,
        fontWeight: '600',
      },
    });
    """
}

#Preview {
    ContentView()
}
