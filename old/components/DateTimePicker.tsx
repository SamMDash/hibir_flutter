import React, { useState, useMemo, useCallback, useEffect } from 'react';
import {
  FlatList,
  Modal,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
  ViewStyle,
  TextStyle,
} from 'react-native';
import { EtDatetime, ETC } from 'abushakir';
import PropTypes from 'prop-types';
import { styles } from './styles';

// Define Types for Props
interface CalendarProps {
  onDateSelect: (selectedDate: {
    day: number;
    month: number;
    year: number;
    monthName: string;
  }) => void;
  initialDate?: { year: number; month: number; day: number } | null;
  dateFormat?: string;
  customStyles?: { [key: string]: ViewStyle | TextStyle };
  buttonText: string;
  showText: boolean;
}

export default function Calendar({
  onDateSelect,
  showText,
  initialDate = null,
  dateFormat = 'MMMM DD, YYYY',
  customStyles = {},
  buttonText,
}: CalendarProps) {
  const today = useMemo(() => new EtDatetime(), []);
  const etDate = useMemo(() => new ETC(today.year), [today.year]);
  const ethiopianMonthsAmharic = useMemo(() => etDate.allMonths, [etDate]);
  const weekDays = useMemo(() => etDate.weekdays, [etDate]);

  const [selectedMonth, setSelectedMonth] = useState<number>(
    initialDate ? initialDate.month : today.month
  );
  const [selectedDay, setSelectedDay] = useState<number>(
    initialDate ? initialDate.day : today.day
  );
  const [selectedYear, setSelectedYear] = useState<number>(
    initialDate ? initialDate.year : today.year
  );
  const [ethiopianDate, setEthiopianDate] = useState<EtDatetime>(today);
  const [showCalendarModal, setShowCalendarModal] = useState<boolean>(false);
  const [showPicker, setShowPicker] = useState<{
    month: boolean;
    year: boolean;
  }>({ month: false, year: false });

  const getDaysInMonth = useCallback((year: number, month: number): number => {
    const monthDays = [30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 5];
    if (new EtDatetime(year).isLeap && month === 12) monthDays[12] = 6;
    return monthDays[month];
  }, []);

  const handleDaySelect = useCallback(
    (day: number) => {
      setSelectedDay(day);
      setEthiopianDate(
        (prevDate) => new EtDatetime(selectedYear, selectedMonth, day)
      );

      setShowCalendarModal(false);

      if (onDateSelect) {
        onDateSelect({
          day,
          month: selectedMonth,
          year: selectedYear,
          monthName: ethiopianMonthsAmharic[selectedMonth],
        });
      }
    },
    [selectedYear, selectedMonth, onDateSelect, ethiopianMonthsAmharic]
  );

  const handleMonthChange = useCallback(
    (direction: number) => {
      setSelectedMonth((prevMonth) => {
        let newMonth = prevMonth + direction;
        let newYear = selectedYear;

        if (newMonth > 12) {
          newMonth = 0;
          newYear += 1;
        } else if (newMonth < 0) {
          newMonth = 12;
          newYear -= 1;
        }

        setSelectedYear(newYear);
        return newMonth;
      });
    },
    [selectedYear]
  );

  const handleSelectMonth = (month: number) => {
    setSelectedMonth(month);
    setShowPicker((prev) => ({ ...prev, month: false }));
  };

  const handleSelectYear = (year: number) => {
    setSelectedYear(year);
    setShowPicker((prev) => ({ ...prev, year: false }));
  };

  // Infinite Scroll for Year Picker
  const [yearRange, setYearRange] = useState<number[]>(
    Array.from({ length: 50 }, (_, i) => selectedYear - 25 + i)
  );
  const loadMoreYears = () => {
    const newYears = Array.from(
      { length: 50 },
      (_, i) => selectedYear - 25 + i + yearRange.length
    );
    setYearRange((prev) => [...prev, ...newYears]);
  };

  // Memoize calendar rendering to prevent recalculations
  const renderCalendar = useMemo(() => {
    const daysInSelectedMonth = getDaysInMonth(selectedYear, selectedMonth);
    const firstDayOfMonth = new EtDatetime(selectedYear, selectedMonth, 1)
      .weekday;
    const prevMonth = selectedMonth === 0 ? 11 : selectedMonth - 1;
    const prevMonthDays = getDaysInMonth(selectedYear, prevMonth);
    const nextMonth = selectedMonth === 11 ? 0 : selectedMonth + 1;
    const nextMonthDays = getDaysInMonth(selectedYear, nextMonth);

    const previousMonthDays = Array.from(
      { length: firstDayOfMonth },
      (_, i) => prevMonthDays - (firstDayOfMonth - 1 - i)
    );
    const totalDaysInGrid = previousMonthDays.length + daysInSelectedMonth;
    const rowsRequired = Math.ceil(totalDaysInGrid / 7);
    const nextMonthDaysCount = 7 * rowsRequired - totalDaysInGrid;
    const nextMonthDaysArr = Array.from(
      { length: nextMonthDaysCount },
      (_, i) => i + 1
    );

    const allDays = [
      ...previousMonthDays,
      ...Array.from({ length: daysInSelectedMonth }, (_, i) => i + 1),
      ...nextMonthDaysArr,
    ];

    const weeks = [];
    for (let i = 0; i < allDays.length; i += 7) {
      weeks.push(allDays.slice(i, i + 7));
    }

    return (
      <FlatList
        data={weeks}
        keyExtractor={(item, index) => index.toString()}
        renderItem={({ item, index }) => (
          <View style={customStyles.weekRow || styles.weekRow}>
            {item.map((day, dayIndex) => {
              const globalIndex = index * 7 + dayIndex;
              const isPreviousMonthDay = globalIndex < previousMonthDays.length;
              const isNextMonthDay =
                globalIndex >= previousMonthDays.length + daysInSelectedMonth;
              const isSelectedMonthDay = !isPreviousMonthDay && !isNextMonthDay;

              return (
                <TouchableOpacity
                  key={dayIndex}
                  style={[
                    customStyles.dayButton || styles.dayButton,
                    day === selectedDay && selectedMonth === ethiopianDate.month
                      ? customStyles.dayButtonActive || styles.dayButtonActive
                      : customStyles.dayButtonInactive ||
                        styles.dayButtonInactive,
                    !day
                      ? customStyles.dayButtonEmpty || styles.dayButtonEmpty
                      : null,
                    isPreviousMonthDay
                      ? customStyles.previousMonthDay || styles.previousMonthDay
                      : null,
                    isNextMonthDay
                      ? customStyles.nextMonthDay || styles.nextMonthDay
                      : null,
                  ]}
                  onPress={() => handleDaySelect(day)}
                  disabled={!isSelectedMonthDay}>
                  {day && (
                    <Text style={customStyles.dayText || styles.dayText}>
                      {day}
                    </Text>
                  )}
                </TouchableOpacity>
              );
            })}
          </View>
        )}
        initialNumToRender={20} // Controls initial renders
        maxToRenderPerBatch={5} // Limits the number of items to render per batch
        windowSize={5} // Controls the window size for pre-rendered items
      />
    );
  }, [
    selectedMonth,
    selectedYear,
    selectedDay,
    handleDaySelect,
    ethiopianDate.month,
    getDaysInMonth,
    customStyles,
  ]);

  // Set selected day when Ethiopian date changes
  useEffect(() => {
    setSelectedDay(ethiopianDate.day);
  }, [ethiopianDate]);

  return (
    <View style={customStyles.container || styles.container}>
      <TouchableOpacity
        style={customStyles.button || styles.button}
        onPress={() => setShowCalendarModal(true)}>
        <Text style={customStyles.buttonText || styles.buttonText}>
          {buttonText}
        </Text>
      </TouchableOpacity>

      <Text style={customStyles.dateText || styles.dateText}>
        {showText
          ? `${ethiopianMonthsAmharic[ethiopianDate.month]} ${
              ethiopianDate.day
            }, ${ethiopianDate.year ?? ''} ዓ.ም`
          : null}
      </Text>

      {/* Calendar Modal */}
      <Modal
        visible={showCalendarModal}
        animationType="slide"
        transparent
        onRequestClose={() => setShowCalendarModal(false)}>
        <View style={customStyles.modalContainer || styles.modalContainer}>
          <View
            style={customStyles.calendarContainer || styles.calendarContainer}>
            <View style={customStyles.navContainer || styles.navContainer}>
              <TouchableOpacity
                style={customStyles.navButton || styles.navButton}
                onPress={() => handleMonthChange(-1)}>
                <Text
                  style={customStyles.navButtonText || styles.navButtonText}>
                  ❮
                </Text>
              </TouchableOpacity>

              <TouchableOpacity
                style={customStyles.navButton || styles.navButton}
                onPress={() => setShowPicker({ ...showPicker, month: true })}>
                <Text
                  style={customStyles.navButtonText || styles.navButtonText}>
                  {ethiopianMonthsAmharic[selectedMonth]}
                </Text>
              </TouchableOpacity>

              <TouchableOpacity
                style={customStyles.navButton || styles.navButton}
                onPress={() => setShowPicker({ ...showPicker, year: true })}>
                <Text
                  style={customStyles.navButtonText || styles.navButtonText}>
                  {selectedYear}
                </Text>
              </TouchableOpacity>

              <TouchableOpacity
                style={customStyles.navButton || styles.navButton}
                onPress={() => handleMonthChange(1)}>
                <Text
                  style={customStyles.navButtonText || styles.navButtonText}>
                  ❯
                </Text>
              </TouchableOpacity>
            </View>

            <View style={customStyles.weekdayRow || styles.weekdayRow}>
              {weekDays.map((day, index) => (
                <Text
                  key={index}
                  style={customStyles.weekdayText || styles.weekdayText}>
                  {day}
                </Text>
              ))}
            </View>

            {renderCalendar}

            <TouchableOpacity
              style={customStyles.closeButton || styles.closeButton}
              onPress={() => setShowCalendarModal(false)}>
              <Text
                style={customStyles.closeButtonText || styles.closeButtonText}>
                ቀን ምርጫ ዝጋ
              </Text>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>

      <Modal
        visible={showPicker.month}
        transparent
        animationType="slide"
        onRequestClose={() =>
          setShowPicker((prev) => ({ ...prev, month: false }))
        }>
        <View style={styles.modalContainer}>
          <View style={styles.pickerContainer}>
            <FlatList
              data={ethiopianMonthsAmharic}
              keyExtractor={(item, index) => index.toString()}
              renderItem={({ item, index }) => (
                <TouchableOpacity
                  style={[
                    styles.pickerItem,
                    index === selectedMonth && styles.pickerItemSelected,
                  ]}
                  onPress={() => handleSelectMonth(index)}>
                  <Text style={styles.pickerText}>{item}</Text>
                </TouchableOpacity>
              )}
              style={{ maxHeight: 300 }}
              showsVerticalScrollIndicator={false}
            />
            <TouchableOpacity
              style={styles.closeButton}
              onPress={() =>
                setShowPicker((prev) => ({ ...prev, month: false }))
              }>
              <Text style={styles.closeButtonText}>ወር ምርጫ ዝጋ</Text>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>

       {/* Year Picker Modal */}
      <Modal visible={showPicker.year} transparent animationType="slide" onRequestClose={() => setShowPicker((prev) => ({ ...prev, year: false }))}>
        <View style={styles.modalContainer}>
          <View style={styles.pickerContainer}>
            <FlatList
              data={yearRange}
              keyExtractor={(item) => item.toString()}
              renderItem={({ item }) => (
                <TouchableOpacity
                  style={[styles.pickerItem, item === selectedYear && styles.pickerItemSelected]}
                  onPress={() => handleSelectYear(item)}
                >
                  <Text style={styles.pickerText}>{item}</Text>
                </TouchableOpacity>
              )}
              showsVerticalScrollIndicator={false}
              onEndReached={loadMoreYears}
              onEndReachedThreshold={0.1}
              style={{ maxHeight: 300 }}
            />
            <TouchableOpacity style={styles.closeButton} onPress={() => setShowPicker((prev) => ({ ...prev, year: false }))}>
              <Text style={styles.closeButtonText}>ዓመት ምርጫ ዝጋ</Text>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>
    </View>
  );
}

// Prop types for validation
Calendar.propTypes = {
  onDateSelect: PropTypes.func.isRequired,
  initialDate: PropTypes.shape({
    year: PropTypes.number,
    month: PropTypes.number,
    day: PropTypes.number,
  }),
  dateFormat: PropTypes.string,
  customStyles: PropTypes.object,
  buttonText: PropTypes.string.isRequired, // Add this for buttonText validation
};
