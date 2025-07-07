import React, { useState } from "react";
import { View, ScrollView, Modal, TouchableOpacity } from "react-native";
import { Button, Text } from "react-native-paper";
import { styles } from './assets/styles'; // Import your shared styles

const SofaScoreCalculator: React.FC = () => {
  const [paO2FiO2, setPaO2FiO2] = useState<number | null>(null);
  const [platelets, setPlatelets] = useState<number | null>(null);
  const [bilirubin, setBilirubin] = useState<number | null>(null);
  const [bloodPressure, setBloodPressure] = useState<number | null>(null);
  const [gcs, setGcs] = useState<number | null>(null);
  const [creatinine, setCreatinine] = useState<number | null>(null);
  const [score, setScore] = useState<number | null>(null);

  // Modal states
  const [visiblePaO2FiO2Modal, setVisiblePaO2FiO2Modal] = useState(false);
  const [visiblePlateletsModal, setVisiblePlateletsModal] = useState(false);
  const [visibleBilirubinModal, setVisibleBilirubinModal] = useState(false);
  const [visibleBloodPressureModal, setVisibleBloodPressureModal] = useState(false);
  const [visibleGcsModal, setVisibleGcsModal] = useState(false);
  const [visibleCreatinineModal, setVisibleCreatinineModal] = useState(false);

  // Modal options
  const paO2FiO2Options = [
    { label: ">400 mmHg (0 points)", value: 0 },
    { label: "301 to 400 mmHg (1 point)", value: 1 },
    { label: "≤300 mmHg (2 points)", value: 2 },
    { label: "101 to 200 mmHg with ventilatory support (3 points)", value: 3 },
    { label: "≤100 mmHg with ventilatory support (4 points)", value: 4 },
  ];

  const plateletsOptions = [
    { label: ">150 x10^3/mm3 (0 points)", value: 0 },
    { label: "101 to 150 x10^3/mm3 (1 point)", value: 1 },
    { label: "51 to 100 x10^3/mm3 (2 points)", value: 2 },
    { label: "21 to 50 x10^3/mm3 (3 points)", value: 3 },
    { label: "≤20 x10^3/mm3 (4 points)", value: 4 },
  ];

  const bilirubinOptions = [
    { label: "<1.2 mg/dL (0 points)", value: 0 },
    { label: "1.2 to 1.9 mg/dL (1 point)", value: 1 },
    { label: "2 to 5.9 mg/dL (2 points)", value: 2 },
    { label: "6 to 11.9 mg/dL (3 points)", value: 3 },
    { label: ">12 mg/dL (4 points)", value: 4 },
  ];

  const bloodPressureOptions = [
    { label: "Hypotension absent (0 points)", value: 0 },
    { label: "Mean arterial pressure <70 mmHg (1 point)", value: 1 },
    { label: "On dopamine ≤5 mcg/kg/min or any dobutamine (2 points)", value: 2 },
    { label: "On dopamine >5 mcg/kg/min, epinephrine ≤0.1 mcg/kg/min, or norepinephrine ≤0.1 mcg/kg/min (3 points)", value: 3 },
    { label: "On dopamine >15 mcg/kg/min, epinephrine >0.1 mcg/kg/min, or norepinephrine >0.1 mcg/kg/min (4 points)", value: 4 },
  ];

  const gcsOptions = [
    { label: "15 (0 points)", value: 0 },
    { label: "13 to 14 (1 point)", value: 1 },
    { label: "10 to 12 (2 points)", value: 2 },
    { label: "6 to 9 (3 points)", value: 3 },
    { label: "<6 (4 points)", value: 4 },
  ];

  const creatinineOptions = [
    { label: "<1.2 mg/dL (0 points)", value: 0 },
    { label: "1.2 to 1.9 mg/dL (1 point)", value: 1 },
    { label: "2 to 3.4 mg/dL (2 points)", value: 2 },
    { label: "3.5 to 4.9 mg/dL (3 points)", value: 3 },
    { label: ">5 mg/dL (4 points)", value: 4 },
  ];

  // Handlers
  const handleSelectModal = (type: string, value: number) => {
    switch (type) {
      case "paO2FiO2":
        setPaO2FiO2(value);
        setVisiblePaO2FiO2Modal(false);
        break;
      case "platelets":
        setPlatelets(value);
        setVisiblePlateletsModal(false);
        break;
      case "bilirubin":
        setBilirubin(value);
        setVisibleBilirubinModal(false);
        break;
      case "bloodPressure":
        setBloodPressure(value);
        setVisibleBloodPressureModal(false);
        break;
      case "gcs":
        setGcs(value);
        setVisibleGcsModal(false);
        break;
      case "creatinine":
        setCreatinine(value);
        setVisibleCreatinineModal(false);
        break;
      default:
        break;
    }
  };

  const calculateSOFA = () => {
    let totalScore = 0;

    if (paO2FiO2 !== null) totalScore += paO2FiO2;
    if (platelets !== null) totalScore += platelets;
    if (bilirubin !== null) totalScore += bilirubin;
    if (bloodPressure !== null) totalScore += bloodPressure;
    if (gcs !== null) totalScore += gcs;
    if (creatinine !== null) totalScore += creatinine;

    setScore(totalScore);
  };

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>SOFA Score Calculator</Text>

        {/* Optional Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            The SOFA score is used to assess the severity of organ dysfunction. It evaluates respiratory, coagulation, liver, cardiovascular, neurological, and renal functions.
            Select appropriate values for each parameter to calculate the score.
          </Text>
        </View>

        <View style={styles.card}>
          {/* PaO2/FiO2 Modal */}
          <TouchableOpacity onPress={() => setVisiblePaO2FiO2Modal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {paO2FiO2 !== null ? `PaO2/FiO2: ${paO2FiO2}` : "Select PaO2/FiO2"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visiblePaO2FiO2Modal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {paO2FiO2Options.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("paO2FiO2", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>

          {/* Platelets Modal */}
          <TouchableOpacity onPress={() => setVisiblePlateletsModal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {platelets !== null ? `Platelets: ${platelets}` : "Select Platelets"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visiblePlateletsModal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {plateletsOptions.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("platelets", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>

          {/* Bilirubin Modal */}
          <TouchableOpacity onPress={() => setVisibleBilirubinModal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {bilirubin !== null ? `Bilirubin: ${bilirubin}` : "Select Bilirubin"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visibleBilirubinModal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {bilirubinOptions.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("bilirubin", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>

          {/* Blood Pressure Modal */}
          <TouchableOpacity onPress={() => setVisibleBloodPressureModal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {bloodPressure !== null ? `Blood Pressure: ${bloodPressure}` : "Select Blood Pressure"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visibleBloodPressureModal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {bloodPressureOptions.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("bloodPressure", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>

          {/* GCS Modal */}
          <TouchableOpacity onPress={() => setVisibleGcsModal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {gcs !== null ? `GCS: ${gcs}` : "Select GCS"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visibleGcsModal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {gcsOptions.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("gcs", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>

          {/* Creatinine Modal */}
          <TouchableOpacity onPress={() => setVisibleCreatinineModal(true)} style={styles.modalButton}>
            <Text style={styles.modalButtonText}>
              {creatinine !== null ? `Creatinine: ${creatinine}` : "Select Creatinine"}
            </Text>
          </TouchableOpacity>
          <Modal visible={visibleCreatinineModal} transparent={true} animationType="slide">
            <View style={styles.modalOverlay}>
              <View style={styles.modalContainer}>
                {creatinineOptions.map(option => (
                  <TouchableOpacity
                    key={option.value}
                    onPress={() => handleSelectModal("creatinine", option.value)}
                    style={styles.modalItem}
                  >
                    <Text style={styles.modalItemText}>{option.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          </Modal>
        </View>

        {/* Calculate Button */}
        <Button mode="contained" onPress={calculateSOFA} style={styles.button}>
          Calculate SOFA Score
        </Button>

        {/* SOFA Score Result */}
        {score !== null && (
          <View style={styles.resultContainer}>
            <Text style={styles.result}>SOFA Score: {score}</Text>
          </View>
        )}
      </ScrollView>
    </View>
  );
};

export default SofaScoreCalculator;
