// ParentComponent.tsx
import React, { useState, useEffect, useMemo, useCallback } from 'react';
import { View, Text, ScrollView, SafeAreaView, RefreshControl } from 'react-native';
import { Card, Avatar, Divider } from 'react-native-paper';
import { useFonts } from 'expo-font';
import { StatusBar } from 'expo-status-bar';
import Calendar from '@/components/DateTimePicker';
import { EtDatetime } from 'abushakir';
import { calculateGA } from './utils';  // Import the helper function
import { styles } from './styles';

// DateCard Component
const DateCard: React.FC<{
  title: string;
  subtitle: React.ReactNode;
  icon: string;
}> = React.memo(({ title, subtitle, icon }) => (
  <Card style={styles.card}>
    <Card.Title
      title={title}
      titleStyle={styles.cardTitle}
      left={(props) => <Avatar.Icon {...props} icon={icon} />}
    />
    <Divider style={styles.divider} />
    <Card.Content style={styles.cardContent}>
      <Text style={styles.infoText}>{subtitle}</Text>
    </Card.Content>
  </Card>
));

// DisplayGA Component
const DisplayGA: React.FC<{
  ga: any;
  edd: EtDatetime;
  dod: EtDatetime | null;
}> = React.memo(({ ga, edd, dod }) => {
  if (!ga) return <Text style={styles.infoText}>መረጃው ትክክል አይደለም!</Text>;
  if (ga.weeks < 0) return <Text style={styles.infoText}>እርጉዝ አይደሉም!</Text>;

  return (
    <View style={{ margin: 5 }}>
      {ga.diffInDays > 375 && (
        <Text style={{ fontFamily: 'serif', color: 'red' }}>
          Your Data is probably incorrect.
        </Text>
      )}
      <Text style={styles.infoText}>
        በወር፡ {ga.months} ወር ከ {ga.daysInMonth} ቀን
      </Text>
      <Text style={styles.infoText}>
        በሳምንት፡ {ga.weeks} ሳምንት ከ {ga.daysInWeek} ቀን
      </Text>
    </View>
  );
});

// Parent Component
const ParentComponent: React.FC = () => {
  const [dates, setDates] = useState<{
    lnmp: EtDatetime;
    dod: EtDatetime | null;
  }>({ lnmp: new EtDatetime(), dod: null });

  const [ga, setGa] = useState<any | null>(null);
  const [showLnmp, setShowLnmp] = useState<boolean>(true);
  const [showDod, setShowDod] = useState<boolean>(false);
  const [isRefreshing, setIsRefreshing] = useState(false);

  const edd = useMemo(() => {
    return new EtDatetime(dates.lnmp.year, dates.lnmp.month, dates.lnmp.day + 280);
  }, [dates.lnmp]);

  const onRefresh = useCallback(() => {
    setIsRefreshing(true);
    setTimeout(() => {
      setIsRefreshing(false);
      setDates({ lnmp: new EtDatetime(), dod: null });
      setShowDod(false);
    }, 500);
  }, []);

  useEffect(() => {
    const newGa = calculateGA(dates.lnmp, dates.dod);
    setGa(newGa);
  }, [dates]);

  const handleDateSelect = useCallback(
    (type: 'lnmp' | 'dod') => (date: { day: number; month: number; year: number }) => {
      const selectedDate = new EtDatetime(date.year, date.month, date.day);
      setDates((prevDates) => ({
        ...prevDates,
        [type]: selectedDate,
      }));

      if (type === 'dod') setShowDod(true);
    },
    []
  );

  return (
    <ScrollView
      contentContainerStyle={styles.scrollViewContainer}
      showsVerticalScrollIndicator={false}
      refreshControl={
        <RefreshControl
          refreshing={isRefreshing}
          onRefresh={onRefresh}
          colors={['#007BFF']}
          tintColor="#007BFF"
        />
      }>
      <SafeAreaView style={styles.safeAreaView}>
        <StatusBar style="dark" />
        <Text style={styles.title}>EDD and GA Calculator</Text>
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            *If you select a "Date of Delivery" (DOD) for a born child please
            refresh the page by swiping down to reset the data and start
            calculating the Gestational Age (GA) for the unborn child.
          </Text>
        </View>
      </SafeAreaView>

      <View style={styles.pickers}>
        <Calendar
          initialDate={dates.lnmp}
          buttonText="Select LNMP"
          customStyles={customStyles}
          onDateSelect={handleDateSelect('lnmp')}
          showText={showLnmp}
        />
        <Calendar
          initialDate={dates.dod}
          buttonText="Select DOD"
          customStyles={customStyles}
          onDateSelect={handleDateSelect('dod')}
          showText={showDod}
        />
      </View>

      <View style={styles.container}>
        <DateCard
          title="ተጠባቂ የመውለጃ ቀን | EDD"
          subtitle={`${edd.monthGeez}, ${edd.dayGeez} (${edd.day}), ${edd.year} ዓ.ም`}
          icon="baby-carriage"
        />
        <DateCard
          title="የእርግዝና ዕድሜ | GA"
          subtitle={<DisplayGA ga={ga} edd={edd} dod={dates.dod} />}
          icon="calendar-clock"
        />
      </View>
    </ScrollView>
  );
};

// App component
const App: React.FC = () => {
  const [fontsLoaded] = useFonts({
    Nyala: require('@/assets/fonts/nyala.ttf'),
  });

  if (!fontsLoaded) {
    return <Text>Loading...</Text>;
  }

  return <ParentComponent />;
};

export default App;

// Custom button styles
const customStyles = {
  button: {
    height: 50,
    backgroundColor: '#4CAF50',
    paddingVertical: 10,
    paddingHorizontal: 20,
    borderRadius: 5,
    alignItems: 'center',
    justifyContent: 'center',
    margin: 15,
    minWidth: 120,
  },
  buttonText: {
    color: '#FFFFFF',
    fontSize: 16,
    fontWeight: 'bold',
    textAlign: 'center',
  },
};
