import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LightControlPage extends StatefulWidget {
  const LightControlPage({super.key});

  @override
  State<LightControlPage> createState() => _LightControlPageState();
}

class _LightControlPageState extends State<LightControlPage> {
  // State variables for the UI
  bool _isLightOn = false;
  String _deviceName = "Device Control"; // Default title
  String? _deviceGuid;
  bool _isBusy = false; // New state to track if a command is in progress
  String _languageCode = 'en'; // Default to English

  // The communication bridge to the native Android side
  static const platform = MethodChannel('com.six.iot/device_control');

  // --- Localization Data ---
  static const Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'light_is_on': 'Light is on',
      'light_is_off': 'Light is off',
      'turn_on': 'Turn on',
      'turn_off': 'Turn off',
      'device_not_responding': 'Device did not respond. Please try again.',
    },
    'zh': {
      'light_is_on': '灯亮着',
      'light_is_off': '灯关着',
      'turn_on': '打开',
      'turn_off': '关掉',
      'device_not_responding': '设备无响应，请重试。'
    },
  };

  String _getLocalizedString(String key) {
    return _localizedStrings[_languageCode]?[key] ?? _localizedStrings['en']![key]!;
  }
  // ------------------------

  @override
  void initState() {
    super.initState();
    // Set up the handler for messages coming FROM native TO Flutter
    platform.setMethodCallHandler(_handleMethodCall);
    // After the first frame, signal to the native side that the UI is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      platform.invokeMethod('flutterUiReady');
    });
  }

  // Handles incoming method calls from the native side
  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'setInitialData':
        final Map args = call.arguments;
        if (mounted) {
          setState(() {
            _deviceName = args['name'] ?? "Device Control";
            _deviceGuid = args['guid'];
            _isLightOn = (args['on'] ?? 0) == 1;
            _languageCode = args['language'] == 'zh' ? 'zh' : 'en'; // Set language
          });
        }
        break;
      case 'updateLightState':
        final Map args = call.arguments;
        final bool newState = args['isOn'] ?? false;
        if (mounted) {
          setState(() {
            _isLightOn = newState;
            _isBusy = false;
          });
        }
        break;
      default:
        break;
    }
  }

  // Sends a command FROM Flutter TO native
  Future<void> _toggleLight() async {
    if (_deviceGuid == null || _isBusy) return;

    setState(() {
      _isBusy = true;
    });

    const timeout = Duration(seconds: 20);
    Future.delayed(timeout, () {
      if (mounted && _isBusy) {
        setState(() {
          _isBusy = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_getLocalizedString('device_not_responding')), // Localized message
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });

    try {
      await platform.invokeMethod('toggleLight', {
        'newState': !_isLightOn,
        'deviceGuid': _deviceGuid,
      });
    } on PlatformException catch (e) {
      debugPrint("Failed to toggle light: '${e.message}'.");
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLightIndicator(),
                const SizedBox(height: 40),
                _buildControlButton(),
              ],
            ),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'ID: ${_deviceGuid ?? "loading..."}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightIndicator() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (Rect bounds) {
            return RadialGradient(
              center: Alignment.center,
              radius: 0.7,
              colors: _isLightOn
                  ? [
                      Colors.yellow.shade700.withOpacity(0.8),
                      Colors.yellow.shade700.withOpacity(0.3),
                      Colors.transparent,
                    ]
                  : [
                      Colors.grey.withOpacity(0.3),
                      Colors.grey.withOpacity(0.1),
                      Colors.transparent,
                    ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: Icon(
            _isLightOn ? Icons.lightbulb : Icons.lightbulb_outline,
            size: 100,
            color: _isLightOn ? Colors.yellow.shade700 : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _isLightOn ? _getLocalizedString('light_is_on') : _getLocalizedString('light_is_off'), // Localized text
          style: TextStyle(
            color: _isLightOn ? Colors.orange.shade800 : Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton() {
    return ElevatedButton.icon(
      onPressed: _isBusy ? null : _toggleLight,
      icon: _isBusy
          ? Container(
              width: 24,
              height: 24,
              padding: const EdgeInsets.all(2.0),
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            )
          : Icon(_isLightOn ? Icons.power_off : Icons.power),
      label: Text(_isLightOn ? _getLocalizedString('turn_off') : _getLocalizedString('turn_on')), // Localized text
      style: ElevatedButton.styleFrom(
        backgroundColor: _isLightOn ? Colors.red.shade700 : Colors.green.shade600,
        foregroundColor: Colors.white,
        disabledBackgroundColor: (_isLightOn ? Colors.red.shade700 : Colors.green.shade600).withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
      ),
    );
  }
}
