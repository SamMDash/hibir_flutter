import React from 'react';
import { ScrollView, Animated, View, Pressable } from 'react-native';
import { Text, ActivityIndicator } from 'react-native-paper';
import { router } from 'expo-router';
import { styles as style } from './assets/styles';

// Utility function for smooth transitions
const useFadeIn = (duration = 300) => {
  const opacity = React.useRef(new Animated.Value(0)).current;

  React.useEffect(() => {
    Animated.timing(opacity, {
      toValue: 1,
      duration,
      useNativeDriver: true,
    }).start();
  }, [opacity, duration]);

  return opacity;
};

// Utility function for loading spinner
const useLoading = (duration = 500) => {
  const [loading, setLoading] = React.useState(true);

  React.useEffect(() => {
    const timer = setTimeout(() => setLoading(false), duration);
    return () => clearTimeout(timer);
  }, [duration]);

  return loading;
};

const calculators = [
  { name: 'CHA2DS2-VASc Calculator', route: 'CHA2DS2VASc' },
  { name: 'CURB-65 Calculator', route: 'Curb65' },
  { name: 'Wells Score Calculator', route: 'DVT' },
  { name: 'SOFA Score Calculator', route: 'Sofa' },
];

export default function Medicine() {
  const fadeIn = useFadeIn();
  const loading = useLoading();

  if (loading) {
    return (
      <View style={styles.loaderContainer}>
        <ActivityIndicator size="large" color="#007bff" />
      </View>
    );
  }

  return (
    <Animated.View style={[styles.container, { opacity: fadeIn }]}>
      <ScrollView contentContainerStyle={styles.contentContainer} showsVerticalScrollIndicator={false}>
      <View style={style.note}>
          <Text style={style.subNote}>Note:</Text>
          <Text style={style.noteText}>
            *The results are intended for educational and reference purposes only. It is important to interpret these values within the context of a full clinical evaluation.
          </Text>
        </View>
        {calculators.map((calc, index) => (
          <Pressable
            key={index}
            onPress={() => router.push(calc.route)}
            style={({ pressed }) => [
              styles.button,
              { backgroundColor: pressed ? '#009688' : '#00796b' }, // Subtle teal color
            ]}
          >
            <Text style={styles.buttonText}>{calc.name}</Text>
          </Pressable>
        ))}
      </ScrollView>
    </Animated.View>
  );
}

const styles = {
  container: {
    flex: 1,
    backgroundColor: '#f4f7fc',
    padding: 20,
  },
  contentContainer: {
    flexGrow: 1,
    justifyContent: 'center',
    backgroundColor: '#f4f7fc',
  },
  button: {
    marginVertical: 10,
    padding: 15,
    borderRadius: 10,
    elevation: 3, // React Native Paper uses elevation for shadow
    alignItems: 'center',
    justifyContent: 'center',
    width: '100%',
  },
  buttonText: {
    fontWeight: 'bold',
    fontSize: 16,
    color: 'white', // Make sure the text is visible on the darker background
  },
  loaderContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'white',
  },
};
