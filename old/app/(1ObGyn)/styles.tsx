import { StatusBar, StyleSheet } from 'react-native';

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f4f7fc',
    padding: 16,
    margin: 0,
  },
  scrollViewContainer: {
    flexGrow: 1,
    justifyContent: 'flex-start',
    backgroundColor: '#f4f7fc',
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    textAlign: 'center',
    marginBottom: 20,
    marginTop: 40,
    color: '#4a90e2',  // Blue color for title
    textDecorationLine: 'underline',
    fontFamily: 'Nyala', // Use Nyala font
  },
  note: {
    color: '#333',
    marginBottom: 16,
    marginHorizontal: 12,
    padding: 12,
    borderLeftWidth: 5,
    borderLeftColor: '#007BFF',
    backgroundColor: '#f7f7f7',
    borderRadius: 8,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 4,
    elevation: 2,
  },

  subNote: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#007BFF',
    marginHorizontal: 12,
    marginVertical: 4,
  },

  noteText: {
    fontSize: 16,
    color: '#333',
    lineHeight: 24,
    fontWeight: '400',
  },
  pickers: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    backgroundColor: '#e6f0ff', 
  },
  card: {
    flex: 1,
    justifyContent: 'flex-start', // Align content to the top
    alignItems: 'stretch', // Ensure content takes up full width
    width: '100%',
    padding: 16,
    elevation: 5,
    backgroundColor: '#ffffff',
    borderRadius: 12,
    marginBottom: 24,
    paddingVertical: 24,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 8,
  },
  safeAreaView: {
    flex: 1,
    paddingTop: StatusBar.currentHeight || 20,
    paddingHorizontal: 16,
  },
  cardTitle: {
    fontFamily: 'Nyala',
    fontSize: 28,
    fontWeight: 'bold',
    color: '#4a90e2',
    fontStyle: 'italic',
    textAlign: 'left', // Align text to the left for proper alignment with the icon
    paddingVertical: 12,
    lineHeight: 34,
    flex: 1, // Make sure the title takes up full space and is not cut off
    flexWrap: 'wrap', // Allow title to wrap if necessary
  },
  infoText: {
    fontSize: 18,
    color: '#4a4a4a',
    lineHeight: 24,
    marginVertical: 8,
    marginHorizontal: 12,
    fontFamily: 'Nyala',
    textAlign: 'left',
    width: '100%', // Ensure subtitle takes up full width
    overflow: 'hidden', // Prevent overflow of long text
  },
  cardContent: {
    flex: 1, // Allow content to take up full height and manage overflow
    justifyContent: 'flex-start', // Align content at the top
    alignItems: 'stretch', // Ensure subtitle and content stretch properly
  },
  divider: {
    marginVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: '#dcdcdc',  // Light gray for divider
  },
});

export { styles };
