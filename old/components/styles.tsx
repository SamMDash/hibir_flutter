import { StyleSheet } from 'react-native';

export const styles = StyleSheet.create({
  // Main container style for the app's screen
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#f9f9f9',
    width: '100%',
  },
  scrollViewContainer: {
    flexGrow: 1,  // Ensure ScrollView container stretches to fit content
    paddingBottom: 20,  // Add bottom padding if needed
    paddingHorizontal: 15,  // Optional horizontal padding for better spacing
  },

  // Title text style
  title: {
    fontSize: 22,
    fontWeight: 'bold',
    marginBottom: 20,
    textAlign: 'center',
    fontFamily: 'Nyala',
  },

  // Button styles
  button: {
    backgroundColor: '#007bff',
    paddingVertical: 10,
    paddingHorizontal: 20,
    borderRadius: 5,
    marginBottom: 20,
  },
  buttonText: {
    color: 'white',
    fontSize: 16,
    fontFamily: 'Nyala',
  },

  // Date display text style
  dateText: {
    fontSize: 18,
    marginBottom: 15,
    marginTop: 15,
    textAlign: 'center',
    fontFamily: 'Nyala',
  },

  // Modal container styles
  modalContainer: {
    width: '90%',
    height: '60%',
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#fff', // Changed to white for a cleaner look
    position: 'absolute',
    top: '20%',
    left: '5%',
    right: '5%',
    bottom: '20%',
    borderRadius: 10,
    overflow: 'hidden',
  },

  // Calendar modal container
  calendarContainer: {
    backgroundColor: 'white',
    width: '100%',
    height: '100%',
    borderRadius: 10,
    padding: 20,
    flex: 1,
    elevation: 5, // Adds shadow on iOS and Android for depth
  },

  // Navigation bar container
  navContainer: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: 10,
  },
  navButton: {
    justifyContent: 'center',
    alignItems: 'center',
    padding: 10,
  },
  navButtonText: {
    color: '#007bff',
    fontSize: 20,
    fontFamily: 'Nyala',
  },

  // Weekday row styles
  weekdayRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: 10,
  },
  weekdayText: {
    fontSize: 16,
    fontWeight: 'bold',
    textAlign: 'center',
    width: 40,
    fontFamily: 'Nyala',
  },

  // Week row styles with flex wrap
  weekRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: 10,
    flexWrap: 'wrap',
  },

  // Day button styles
  dayButton: {
    width: '12%',
    height: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  dayButtonActive: {
    backgroundColor: '#007bff',
  },
  dayButtonInactive: {
    backgroundColor: 'transparent',
  },
  dayButtonEmpty: {
    backgroundColor: 'transparent',
  },

  // Styles for previous/next month day buttons
  previousMonthDay: {
    opacity: 0.3,
    backgroundColor: '#f0f0f0',
  },
  nextMonthDay: {
    opacity: 0.3,
    backgroundColor: '#f0f0f0',
  },

  // Day text styles
  dayText: {
    color: '#000',
    fontFamily: 'Nyala',
  },

  // Close button styles for modals
  closeButton: {
    backgroundColor: '#e94e77',
    padding: 12,
    borderRadius: 10,
    marginTop: 20,
    alignItems: 'center',
  },
  closeButtonText: {
    color: '#fff',
    fontSize: 18,
    fontFamily: 'Nyala',
  },

  // Picker modal container
  pickerContainer: {
    backgroundColor: '#fff',
    width: '80%',
    borderRadius: 20,
    padding: 20,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 5 },
    shadowOpacity: 0.2,
    shadowRadius: 5,
    elevation: 5,
  },

  // Picker item style for selection list
  pickerItem: {
    paddingVertical: 10,
    paddingHorizontal: 15,
    borderBottomWidth: 1,
    borderColor: '#ddd',
  },
  pickerItemSelected: {
    backgroundColor: '#007bff',
  },

  // Picker text style
  pickerText: {
    fontSize: 18,
    color: '#333',
    fontFamily: 'Nyala',
  },
  pickers: {
    flex: 1,
    flexDirection: 'row',
    height: '100%',
    marginVertical: 5,
  },
});