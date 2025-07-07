import React, { useState } from "react";
import { View, ScrollView } from "react-native";
import { Checkbox, Button, Text, Divider } from "react-native-paper";
import { styles } from './assets/styles'; // Import your shared styles

const WellsScoreCalculator: React.FC = () => {
  const [checked, setChecked] = useState({
    paralysis: false,
    bedridden: false,
    tenderness: false,
    swellingLeg: false,
    calfSwelling: false,
    pittingEdema: false,
    collateralVeins: false,
    activeCancer: false,
    alternativeDiagnosis: false,
  });

  const calculateScore = () => {
    let score = 0;

    if (checked.paralysis) score += 1;
    if (checked.bedridden) score += 1;
    if (checked.tenderness) score += 1;
    if (checked.swellingLeg) score += 1;
    if (checked.calfSwelling) score += 1;
    if (checked.pittingEdema) score += 1;
    if (checked.collateralVeins) score += 1;
    if (checked.activeCancer) score += 1;
    if (checked.alternativeDiagnosis) score -= 2;

    return score;
  };

  const getRiskLevel = (score: number) => {
    if (score >= 3) return "High probability of DVT";
    if (score >= 1) return "Moderate probability";
    return "Low probability";
  };

  const score = calculateScore();
  const riskLevel = getRiskLevel(score);

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer} showsVerticalScrollIndicator={false}>
        {/* Title */}
        <Text style={styles.title}>Wells Score for DVT Risk</Text>

        {/* Optional Note */}
        <View style={styles.note}>
          <Text style={styles.subNote}>Note:</Text>
          <Text style={styles.noteText}>
            This calculator estimates the probability of deep vein thrombosis (DVT) based on clinical signs and symptoms.
            Ensure all checkboxes are selected for an accurate score.
          </Text>
        </View>

        <View style={styles.card}>
          {/* Checkbox List */}
          {Object.keys(checked).map((key) => (
            <View key={key} style={styles.checkboxContainer}>
              <Checkbox
                status={checked[key as keyof typeof checked] ? "checked" : "unchecked"}
                onPress={() => setChecked({ ...checked, [key]: !checked[key as keyof typeof checked] })}
              />
              <Text>
                {getCheckboxLabel(key)}
              </Text>
            </View>
          ))}

          <Button
            mode="contained"
            style={styles.button}
            onPress={() => {}}
          >
            Calculate DVT Risk
          </Button>

          {/* Display result */}
          <Divider style={styles.divider} />
          <View style={styles.resultContainer}>
            <Text style={styles.result}>Total Score: {score}</Text>
            <Text style={styles.result}>Risk Level: {riskLevel}</Text>
          </View>

          {/* General Note */}
          <Text style={styles.generalNote}>
            {`DVT: deep vein thrombosis.`}
          </Text>
        </View>
      </ScrollView>
    </View>
  );
};

// Helper function to return checkbox labels
const getCheckboxLabel = (key: string) => {
  const labels: Record<string, string> = {
    paralysis: "Paralysis, paresis, or recent orthopedic casting of lower extremity (1 point)",
    bedridden: "Recently bedridden (more than 3 days) or major surgery within past 4 weeks (1 point)",
    tenderness: "Localized tenderness in deep vein system (1 point)",
    swellingLeg: "Swelling of entire leg (1 point)",
    calfSwelling: "Calf swelling 3 cm greater than other leg (1 point)",
    pittingEdema: "Pitting edema greater in the symptomatic leg (1 point)",
    collateralVeins: "Collateral non-varicose superficial veins (1 point)",
    activeCancer: "Active cancer or cancer treated within 6 months (1 point)",
    alternativeDiagnosis: "Alternative diagnosis more likely than DVT (-2 points)",
  };

  return labels[key] || "";
};

export default WellsScoreCalculator;
