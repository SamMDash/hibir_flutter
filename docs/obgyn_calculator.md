# ObGyn Calculator - Ethiopian Calendar Implementation

## Overview
This is a comprehensive Obstetrics and Gynecology calculator specifically designed for the Ethiopian calendar system. It provides accurate gestational age calculations, estimated delivery dates, and pregnancy milestone tracking.

## Features

### 1. Ethiopian Calendar Support
- **Accurate Conversion**: Proper conversion between Ethiopian and Gregorian calendars using Julian Day Numbers
- **Leap Year Handling**: Correctly handles Ethiopian leap years (every 4 years, when year % 4 == 3)
- **Pagume Support**: Proper handling of the 13th month (Pagume) with 5-6 days

### 2. Gestational Age (GA) Calculation
- **LNMP-based**: Calculates GA from Last Normal Menstrual Period
- **Multiple Formats**: Shows GA in months, weeks, and days
- **Pregnancy Stages**: Automatically detects preterm, term, and post-term pregnancies
- **Trimester Tracking**: Identifies current trimester and milestone dates

### 3. Key Calculations
- **EDD (Estimated Delivery Date)**: LNMP + 280 days (40 weeks)
- **Conception Date**: LNMP + 14 days (estimated ovulation)
- **Trimester Dates**: Automatically calculates when each trimester begins
- **Pregnancy Validation**: Ensures dates are medically reasonable

## Ethiopian Calendar Details

### Calendar Structure
- **13 Months**: 12 months of 30 days each + Pagume (5-6 days)
- **Leap Year**: Every 4 years when (year % 4) == 3
- **New Year**: Meskerem 1 (≈ September 11 Gregorian)

### Month Names (Amharic)
1. መስከረም (Meskerem)
2. ጥቅምት (Tikimt)
3. ሕዳር (Hidar)
4. ታሕሳስ (Tahsas)
5. ጥር (Tir)
6. የካቲት (Yekatit)
7. መጋቢት (Megabit)
8. ሚያዝያ (Miazia)
9. ግንቦት (Ginbot)
10. ሰኔ (Sene)
11. ሐምሌ (Hamle)
12. ነሐሴ (Nehase)
13. ጳጉሜን (Pagume)

## Pregnancy Stages

### Trimesters
- **First Trimester**: 0-13 weeks
- **Second Trimester**: 13-28 weeks  
- **Third Trimester**: 28+ weeks

### Term Classification
- **Preterm Delivery**: < 37 weeks (only shown when DOD is provided)
- **Term Delivery**: 37-42 weeks (only shown when DOD is provided)
- **Post-term Delivery**: > 42 weeks (only shown when DOD is provided)
- **Ongoing Pregnancy**: Current pregnancy status (shown when only LNMP is provided)

## Usage Instructions

### Date Selection Logic
1. **LNMP Only**: 
   - Calculate current gestational age for ongoing pregnancy
   - Shows trimester timeline and pregnancy milestones
   - No delivery stage classification (preterm/term/post-term)
   
2. **LNMP + DOD**: 
   - Calculate gestational age at time of delivery
   - Shows delivery stage classification (preterm/term/post-term)
   - No trimester timeline (pregnancy is completed)

### Date Selection Steps
1. **LNMP Selection**: Choose the first day of the last normal menstrual period
2. **DOD Selection**: Optional - select date of delivery only for completed pregnancies
3. **Calendar Navigation**: Use the Ethiopian calendar picker with Amharic month names

### Results Display
- **EDD Card**: Shows estimated delivery date in Ethiopian calendar
- **Conception Card**: Shows estimated conception date
- **GA Card**: 
  - For ongoing pregnancy: "Current GA" with pregnancy status
  - For completed pregnancy: "GA at Delivery" with delivery stage classification
- **Trimester Card**: Only shown for ongoing pregnancies (no DOD selected)

### Validation
- LNMP cannot be in the future
- Pregnancy duration cannot exceed 320 days (~45 weeks)
- Automatic error detection and user feedback
- DOD must be after LNMP if provided

## Technical Implementation

### Core Classes
- `EthiopianDate`: Handles Ethiopian calendar operations
- `GACalculationResult`: Contains all pregnancy calculation results
- `GAUtils`: Static utility methods for pregnancy calculations
- `ObGynProvider`: State management for the calculator

### Key Methods
- `calculateGA()`: Main gestational age calculation
- `calculateEDD()`: Estimated delivery date calculation
- `calculateConceptionDate()`: Conception date estimation
- `validatePregnancyDates()`: Input validation

### Conversion Algorithm
Uses Julian Day Numbers as an intermediate format for accurate calendar conversion:
1. Gregorian → Julian Day Number
2. Julian Day Number → Ethiopian Calendar
3. All calculations performed using Julian Day Numbers
4. Results converted back to Ethiopian format

## Validation Rules

### Date Validation
- LNMP must not be in the future
- Pregnancy duration must be reasonable (0-320 days)
- Dates must be valid in Ethiopian calendar

### Medical Validation
- Automatic detection of unlikely pregnancy durations
- Warning indicators for extreme values
- Stage-appropriate color coding and icons

## Error Handling
- Clear error messages in user interface
- Graceful handling of invalid dates
- Visual indicators for validation issues
- Refresh mechanism to reset invalid states

## Future Enhancements
- Integration with medical growth charts
- Additional pregnancy milestone tracking
- Export functionality for medical records
- Multi-language support for other Ethiopian languages
