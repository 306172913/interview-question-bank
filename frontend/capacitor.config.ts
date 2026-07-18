import { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.iqb.interviewbank',
  appName: '面试题库学习',
  webDir: 'dist',
  server: {
    // For development with local backend
    cleartext: true,
    androidScheme: 'https',
    // Allow access to local API server from WebView
    allowNavigation: ['localhost', '10.0.2.2']
  },
  android: {
    includePlugins: [],
    allowMixedContent: true
  },
  ios: {
    contentInset: 'automatic',
    allowsLinkPreview: false
  },
  plugins: {
    SplashScreen: {
      launchShowDuration: 2000,
      backgroundColor: '#1A6FF5',
      showSpinner: false
    }
  }
};

export default config;
