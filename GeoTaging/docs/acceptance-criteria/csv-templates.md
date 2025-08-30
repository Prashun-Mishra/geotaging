# CSV Templates for Data Collection

This document provides CSV templates for collecting data in the GeoTagging blockchain system. These templates can be used for offline data collection and batch imports.

## 1. Collection Event Template

```csv
id,timestamp,latitude,longitude,altitude,accuracy,location_name,collector_id,collector_name,collector_organization,herb_type,scientific_name,plant_part,quantity_value,quantity_unit,batch_id,weather_condition,soil_condition,image_references,notes
COL-001,2023-05-15T09:30:00+05:30,32.2432,77.1892,1850,5,Kullu Valley,COL-123,Ramesh Kumar,HHC,Ashwagandha,Withania somnifera,root,12.5,kg,BATCH-ASH-001,Sunny/25C,Sandy loam,IMG-001.jpg|IMG-002.jpg,Healthy plants with good root development
COL-002,2023-05-16T10:15:00+05:30,32.2567,77.1943,1830,4,Kullu Valley,COL-124,Sunita Devi,HHC,Ashwagandha,Withania somnifera,root,10.2,kg,BATCH-ASH-002,Partly cloudy/22C,Sandy loam,IMG-003.jpg|IMG-004.jpg,Smaller roots due to rocky soil patches
COL-003,2023-05-16T14:30:00+05:30,32.2611,77.2021,1810,3,Kullu Valley,COL-123,Ramesh Kumar,HHC,Ashwagandha,Withania somnifera,root,15.7,kg,BATCH-ASH-003,Sunny/26C,Sandy loam,IMG-005.jpg|IMG-006.jpg,Excellent quality with large roots
```

### Field Descriptions

| Field | Description | Example |
|-------|-------------|--------|
| id | Unique identifier for the collection event | COL-001 |
| timestamp | Date and time of collection (ISO 8601) | 2023-05-15T09:30:00+05:30 |
| latitude | Latitude coordinate | 32.2432 |
| longitude | Longitude coordinate | 77.1892 |
| altitude | Altitude in meters | 1850 |
| accuracy | GPS accuracy in meters | 5 |
| location_name | Human-readable location name | Kullu Valley |
| collector_id | Identifier for the collector | COL-123 |
| collector_name | Name of the collector | Ramesh Kumar |
| collector_organization | Collector's organization | HHC |
| herb_type | Type of herb collected | Ashwagandha |
| scientific_name | Scientific name of the herb | Withania somnifera |
| plant_part | Part of the plant collected | root |
| quantity_value | Amount collected | 12.5 |
| quantity_unit | Unit of measurement | kg |
| batch_id | Batch identifier | BATCH-ASH-001 |
| weather_condition | Weather conditions during collection | Sunny/25C |
| soil_condition | Soil conditions at collection site | Sandy loam |
| image_references | References to photos (pipe-separated) | IMG-001.jpg|IMG-002.jpg |
| notes | Additional information | Healthy plants with good root development |

## 2. Processing Step Template

```csv
id,timestamp,processor_id,processor_name,processor_latitude,processor_longitude,processor_address,processor_certifications,input_batch_ids,output_batch_id,process_type,temperature,duration,humidity,operator_id,operator_name,quality_check_performed,quality_check_result,image_references,notes
PROC-001,2023-05-20T10:00:00+05:30,PROC-001,Ayurvedic Extracts Ltd,28.5355,77.2910,"123 Industrial Area, Delhi",GMP|ISO9001,BATCH-ASH-001|BATCH-ASH-002,BATCH-PROC-001,drying,45,72,30,OP-101,Vikram Singh,moisture content,7.5%,IMG-P001.jpg|IMG-P002.jpg,Standard drying protocol followed
PROC-002,2023-05-23T09:15:00+05:30,PROC-001,Ayurvedic Extracts Ltd,28.5355,77.2910,"123 Industrial Area, Delhi",GMP|ISO9001,BATCH-PROC-001,BATCH-PROC-002,grinding,NA,2,40,OP-102,Anita Sharma,particle size,95% < 2mm,IMG-P003.jpg,Uniform particle size achieved
PROC-003,2023-05-25T11:30:00+05:30,PROC-001,Ayurvedic Extracts Ltd,28.5355,77.2910,"123 Industrial Area, Delhi",GMP|ISO9001,BATCH-PROC-002,BATCH-PROC-003,extraction,80,6,NA,OP-103,Deepak Verma,solvent ratio,1:4,IMG-P004.jpg|IMG-P005.jpg,Water extraction method used
```

### Field Descriptions

| Field | Description | Example |
|-------|-------------|--------|
| id | Unique identifier for the processing step | PROC-001 |
| timestamp | Date and time of processing (ISO 8601) | 2023-05-20T10:00:00+05:30 |
| processor_id | Identifier for the processor | PROC-001 |
| processor_name | Name of the processing facility | Ayurvedic Extracts Ltd |
| processor_latitude | Facility latitude coordinate | 28.5355 |
| processor_longitude | Facility longitude coordinate | 77.2910 |
| processor_address | Physical address of the facility | 123 Industrial Area, Delhi |
| processor_certifications | Certifications (pipe-separated) | GMP|ISO9001 |
| input_batch_ids | Input batch IDs (pipe-separated) | BATCH-ASH-001|BATCH-ASH-002 |
| output_batch_id | Output batch ID | BATCH-PROC-001 |
| process_type | Type of processing | drying |
| temperature | Temperature in Celsius | 45 |
| duration | Duration in hours | 72 |
| humidity | Humidity percentage | 30 |
| operator_id | Operator identifier | OP-101 |
| operator_name | Name of the operator | Vikram Singh |
| quality_check_performed | Type of quality check | moisture content |
| quality_check_result | Result of quality check | 7.5% |
| image_references | References to photos (pipe-separated) | IMG-P001.jpg|IMG-P002.jpg |
| notes | Additional information | Standard drying protocol followed |

## 3. Quality Test Template

```csv
id,timestamp,batch_id,lab_id,lab_name,lab_latitude,lab_longitude,lab_address,lab_certifications,test_type,test_method,analyst_id,analyst_name,parameter_1,value_1,unit_1,reference_min_1,reference_max_1,status_1,parameter_2,value_2,unit_2,reference_min_2,reference_max_2,status_2,overall_status,report_reference,notes
TEST-001,2023-05-28T09:00:00+05:30,BATCH-PROC-003,LAB-001,Quality Assurance Laboratories,28.6139,77.2090,"456 Science Park, Delhi",NABL|ISO17025,chemical analysis,HPLC,AN-201,Dr. Priya Singh,Withanolide content,4.2,%,3.0,NA,PASS,Heavy metals,0.05,ppm,NA,0.3,PASS,PASS,REP-001.pdf,Meets all quality specifications
TEST-002,2023-05-29T10:30:00+05:30,BATCH-PROC-003,LAB-001,Quality Assurance Laboratories,28.6139,77.2090,"456 Science Park, Delhi",NABL|ISO17025,microbial testing,Plate count,AN-202,Dr. Rahul Gupta,Total aerobic count,1000,cfu/g,NA,10000,PASS,E. coli,0,cfu/g,NA,0,PASS,PASS,REP-002.pdf,No microbial contamination detected
TEST-003,2023-05-30T11:15:00+05:30,BATCH-PROC-003,LAB-001,Quality Assurance Laboratories,28.6139,77.2090,"456 Science Park, Delhi",NABL|ISO17025,pesticide analysis,GC-MS,AN-203,Dr. Meera Patel,Organophosphates,0.01,ppm,NA,0.1,PASS,Organochlorines,0.005,ppm,NA,0.05,PASS,PASS,REP-003.pdf,No significant pesticide residues detected
```

### Field Descriptions

| Field | Description | Example |
|-------|-------------|--------|
| id | Unique identifier for the quality test | TEST-001 |
| timestamp | Date and time of testing (ISO 8601) | 2023-05-28T09:00:00+05:30 |
| batch_id | Batch identifier being tested | BATCH-PROC-003 |
| lab_id | Laboratory identifier | LAB-001 |
| lab_name | Name of the laboratory | Quality Assurance Laboratories |
| lab_latitude | Laboratory latitude coordinate | 28.6139 |
| lab_longitude | Laboratory longitude coordinate | 77.2090 |
| lab_address | Physical address of the laboratory | 456 Science Park, Delhi |
| lab_certifications | Lab certifications (pipe-separated) | NABL|ISO17025 |
| test_type | Type of test performed | chemical analysis |
| test_method | Method used for testing | HPLC |
| analyst_id | Analyst identifier | AN-201 |
| analyst_name | Name of the analyst | Dr. Priya Singh |
| parameter_1 | First parameter tested | Withanolide content |
| value_1 | Value for first parameter | 4.2 |
| unit_1 | Unit for first parameter | % |
| reference_min_1 | Minimum reference value | 3.0 |
| reference_max_1 | Maximum reference value | NA |
| status_1 | Status of first parameter | PASS |
| parameter_2 | Second parameter tested | Heavy metals |
| value_2 | Value for second parameter | 0.05 |
| unit_2 | Unit for second parameter | ppm |
| reference_min_2 | Minimum reference value | NA |
| reference_max_2 | Maximum reference value | 0.3 |
| status_2 | Status of second parameter | PASS |
| overall_status | Overall test status | PASS |
| report_reference | Reference to full report | REP-001.pdf |
| notes | Additional information | Meets all quality specifications |

## Notes on CSV Usage

1. These templates can be extended with additional fields as needed
2. For offline collection, these can be loaded on mobile devices or printed forms
3. Batch import functionality will validate against these formats
4. Fields with multiple values use pipe (|) as a separator
5. Text fields containing commas must be enclosed in double quotes