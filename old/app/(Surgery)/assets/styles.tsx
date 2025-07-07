import { StyleSheet } from "react-native";

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: "flex-start", 
    padding: 16, 
    margin: 0,
    backgroundColor: "#f4f7fc",  // Light background
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    textAlign: 'center',
    marginBottom: 20,
    marginTop: 40, 
    color: '#4a90e2',  // Blue color for title
    textDecorationLine: 'underline',
  },
  card: {
    flex: 1,
    justifyContent: 'flex-start',
    width: '100%',
    padding: 16,
    borderRadius: 8,
    marginTop: 20,
  },
  input: {
    marginBottom: 16, 
  },
  button: {
    marginTop: 16,
    borderRadius: 8,
  },
  menuButton: {
    marginVertical: 8,
    width: '100%',
    borderRadius: 8,
  },
  buttonText: {
    fontWeight: 'bold',
  },
  comorbidityButton: {
    marginVertical: 8,
    borderRadius: 8,
    width: '100%',
  },
  result: {
    marginTop: 16,
    padding: 10,
    backgroundColor: "#b3e0ff",  // Light blue for result
    fontSize: 18,
    lineHeight: 24,
    borderRadius: 5,
    fontWeight: "bold",
    color: "#333333",  // Dark text for contrast
  },
  resultContainer: {
    marginTop: 16,
    padding: 12,
    backgroundColor: "#e6f0ff",  // Lighter blue for result container
    borderRadius: 8,
    alignItems: 'center',
  },
  resultHeader: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#007BFF',  // Blue color for header
    marginVertical: 5,
  },
  resultValue: {
    fontSize: 16,
    color: '#333',  // Dark text for result value
    marginVertical: 5,
  },
  resultDetail: {
    fontSize: 14,
    color: '#555',  // Slightly lighter dark color for detail
    marginVertical: 5,
  },
  checkboxContainer: {
    marginVertical: 16,
    justifyContent: 'center',
  },
  scrollContainer: {
    flexGrow: 1, 
    justifyContent: 'flex-start', 
  },
  menuContainer: {
    paddingBottom: 20,  // Optional: Adds space below menu for better visibility
  },
  
  note: {
    fontSize: 16,
    color: '#333',  // Dark text for note
    marginBottom: 10,
    marginHorizontal: 10,
    padding: 10,
    borderLeftWidth: 4,
    borderLeftColor: '#007BFF',  // Blue border left
    backgroundColor: '#f9f9f9',  // Light background for notes
    borderRadius: 5,
  },
  subNote: {
    fontWeight: 'bold',
    color: '#007BFF',  // Blue color for subnote
    marginHorizontal: 10,
    marginVertical: 2,
  },
  noteText: {
  fontSize: 16,
  color: '#333',
  lineHeight: 24,
  fontWeight: '400',
},
  divider: {
    marginVertical: 12,  // Adds vertical spacing around the divider
    borderBottomWidth: 1,  // Creates the divider line
    borderBottomColor: '#dcdcdc',  // Light gray color for the divider line
  },
  notesContainer: {
    marginTop: 16,         // Adds spacing from the top
    paddingHorizontal: 16, // Ensures padding on the left and right for better alignment
    paddingVertical: 12,   // Adds some vertical padding for spacing between content and edges
    backgroundColor: '#FFF', // White background for a clean look
    borderRadius: 10,      // Rounded corners for a more modern design
    shadowColor: '#000',   // Shadow for Android elevation
    shadowOffset: { width: 0, height: 4 },  // Slightly elevated shadow
    shadowOpacity: 0.1,    // Subtle shadow opacity for a floating effect
    shadowRadius: 6,       // Soft shadow edges
    elevation: 5,          // Elevation for Android devices to simulate shadow
  },

  // General style for each note
  generalNote: {
    fontSize: 16,         // Standard text size for readability
    color: "#333333",     // Darker text for contrast (good for light mode)
    lineHeight: 24,       // Adds some space between lines for better readability
    marginBottom: 12,     // Margin to space out each note vertically
    fontWeight: '400',    // Normal weight for the text
  },
  modalOverlay: {
  flex: 1,
  backgroundColor: 'rgba(0, 0, 0, 0)', // Transparent overlay
  justifyContent: 'center',
  alignItems: 'center',
},

modalContainer: {
  width: '90%',
  maxWidth: 400,
  backgroundColor: '#f2f2f2', // Light gray background
  borderRadius: 12, // Rounded corners
  padding: 20,
  alignItems: 'center',
  borderWidth: 1,
  borderColor: '#e0e0e0', // Light border color
  shadowColor: '#000', // Shadow for the modal
  shadowOffset: { width: 0, height: 4 },
  shadowOpacity: 0.1,
  shadowRadius: 10,
  elevation: 5, // Elevation for Android shadow
},

modalItem: {
  paddingVertical: 16,
  width: '100%',
  borderBottomWidth: 1,
  borderBottomColor: '#f0f0f0', // Light border between items
},

modalItemText: {
  fontSize: 18,
  color: '#333', // Dark text color
  textAlign: 'center',
  lineHeight: 24,
  fontWeight: '500', // Semi-bold text
},

modalButton: {
  width: '100%',
  backgroundColor: '#e0e0e0', // Background color for buttons
  borderRadius: 8,
  paddingVertical: 12,
  alignItems: 'center',
  marginVertical: 8,
},

modalButtonText: {
  fontSize: 16,
  fontWeight: 'bold', // Bold text for button labels
},
});

export { styles };
