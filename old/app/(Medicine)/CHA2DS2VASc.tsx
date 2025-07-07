import React, { useState } from "react";
import { View, Text, Dimensions, ScrollView, TouchableOpacity, Modal } from "react-native";
import { Button, Card, Divider } from "react-native-paper";
import { styles } from './assets/styles';

const { height } = Dimensions.get('window');

const CHA2DS2VAScCalculator: React.FC = () => {
  const [sex, setSex] = useState<string>("");
  const [age, setAge] = useState<string>("");
  const [heartFailure, setHeartFailure] = useState<boolean>(false);
  const [hypertension, setHypertension] = useState<boolean>(false);
  const [diabetes, setDiabetes] = useState<boolean>(false);
  const [strokeHistory, setStrokeHistory] = useState<boolean>(false);
  const [vascularDisease, setVascularDisease] = useState<boolean>(false);

  const [visibleSexModal, setVisibleSexModal] = useState<boolean>(false);
  const [visibleAgeModal, setVisibleAgeModal] = useState<boolean>(false);

  const sexOptions = [
    { label: "Female (1 point)", value: "1" },
    { label: "Male (0 points)", value: "0" },
  ];

  const ageOptions = [
    { label: "≤64 years old (0 points)", value: "0" },
    { label: "65 to 74 years old (1 point)", value: "1" },
    { label: "≥75 years old (2 points)", value: "2" },
  ];

  const calculateScore = () => {
    let score = 0;
    if (sex === "1") score += 1;
    if (age === "1") score += 1;
    if (age === "2") score += 2;
    if (heartFailure) score += 1;
    if (hypertension) score += 1;
    if (diabetes) score += 1;
    if (strokeHistory) score += 2;
    if (vascularDisease) score += 1;
    return score;
  };

  const getStrokeRate = (score: number) => {
    switch (score) {
      case 0: return "0.2% per year";
      case 1: return "0.6% per year";
      case 2: return "2.2% per year";
      case 3: return "3.2% per year";
      case 4: return "4.8% per year";
      case 5: return "7.2% per year";
      case 6: return "9.7% per year";
      case 7: return "11.1% per year";
      case 8: return "11% per year";
      case 9: return "12.2% per year";
      default: return "N/A";
    }
  };

  const score = calculateScore();
  const strokeRate = getStrokeRate(score);
  const allSelected = sex && age;

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        <Text style={styles.title}>CHA2DS2-VASc Stroke Risk Calculator</Text>
        
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            This calculator estimates stroke risk based on the CHA2DS2-VASc score. Make sure to select all options for an accurate result.
          </Text>
        </View>

        <View style={styles.card}>
            
            {/* Sex Modal */}
            <TouchableOpacity onPress={() => setVisibleSexModal(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{sex ? (sex === "1" ? "Female (1 point)" : "Male (0 points)") : "Select Sex"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleSexModal} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {sexOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => {
                        setSex(option.value);
                        setVisibleSexModal(false);
                      }}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>
            
            {/* Age Modal */}
            <TouchableOpacity onPress={() => setVisibleAgeModal(true)} style={styles.modalButton}>
              <Text style={styles.modalButtonText}>{age ? (age === "0" ? "≤64 years old (0 points)" : age === "1" ? "65 to 74 years old (1 point)" : "≥75 years old (2 points)") : "Select Age"}</Text>
            </TouchableOpacity>
            <Modal visible={visibleAgeModal} transparent={true} animationType="slide">
              <View style={styles.modalOverlay}>
                <View style={styles.modalContainer}>
                  {ageOptions.map((option) => (
                    <TouchableOpacity
                      key={option.value}
                      onPress={() => {
                        setAge(option.value);
                        setVisibleAgeModal(false);
                      }}
                      style={styles.modalItem}
                    >
                      <Text style={styles.modalItemText}>{option.label}</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              </View>
            </Modal>

            <View style={styles.buttonContainer}>
              <Button mode={heartFailure ? "contained" : "outlined"} onPress={() => setHeartFailure(!heartFailure)} style={styles.comorbidityButton} labelStyle={styles.buttonText}>
                Heart Failure (1 point)
              </Button>
              <Button mode={hypertension ? "contained" : "outlined"} onPress={() => setHypertension(!hypertension)} style={styles.comorbidityButton} labelStyle={styles.buttonText}>
                Hypertension (1 point)
              </Button>
              <Button mode={diabetes ? "contained" : "outlined"} onPress={() => setDiabetes(!diabetes)} style={styles.comorbidityButton} labelStyle={styles.buttonText}>
                Diabetes Mellitus (1 point)
              </Button>
              <Button mode={strokeHistory ? "contained" : "outlined"} onPress={() => setStrokeHistory(!strokeHistory)} style={styles.comorbidityButton} labelStyle={styles.buttonText}>
                History of Stroke, TIA, or Thromboembolism (2 points)
              </Button>
              <Button mode={vascularDisease ? "contained" : "outlined"} onPress={() => setVascularDisease(!vascularDisease)} style={styles.comorbidityButton} labelStyle={styles.buttonText}>
                Vascular Disease (1 point)
              </Button>
            </View>

            <Divider style={styles.divider} />
            
            {allSelected && (
              <View style={styles.resultContainer}>
                <Text style={styles.result}>Total Score: {score}</Text>
                <Text style={styles.result}>Unadjusted Stroke Rate: {strokeRate}</Text>
              </View>
            )}
        </View>
      </ScrollView>
    </View>
  );
};

export default CHA2DS2VAScCalculator;
