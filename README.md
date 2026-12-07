
# 🚆 UK Rail Performance Intelligence
### End-to-End Data Analytics, Machine Learning & Investment Prioritisation

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Scikit Learn](https://img.shields.io/badge/Scikit_Learn-F7931E?style=for-the-badge&logo=scikitlearn&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=for-the-badge&logo=pandas&logoColor=white)

---

## 📌 Project Overview

UK Rail Performance Intelligence is an end-to-end analytics project designed to evaluate the operational performance, passenger impact and investment priorities of railway operators across Great Britain.

Using publicly available data from the Office of Rail and Road (ORR), this project combines SQL-based data management, Python-based statistical analysis, machine learning, explainable AI and interactive Power BI dashboards to transform complex railway datasets into actionable business insights.

The project goes beyond traditional reporting by incorporating predictive and prescriptive analytics to support proactive operational planning and evidence-based investment decisions.

---

## 🎯 Business Problem

Railway operators face significant challenges related to train cancellations, delays, passenger dissatisfaction and operational inefficiencies.

With limited resources available for operational improvements, decision-makers need to understand:

- Which railway operators demonstrate the poorest reliability?
- What are the major causes of railway disruption?
- How do cancellations and delays affect passengers and compensation claims?
- Are differences in operator performance statistically significant?
- Can future operational disruption be predicted using machine learning?
- Which railway operators should be prioritised for improvement investment?

This project addresses these questions through an integrated analytical and decision-support framework.

---

## 📈 Project Highlights

| Metric | Result |
|---|---:|
| Total Passenger Journeys | 22.76 Billion |
| Total Delay Minutes | 102.26 Million |
| Total Compensation Claims | 45.40 Million |
| Compensation Claims Approval Rate | 81.24% |
| Overall Cancellation Rate | 3.44% |
| Operators Assessed for Investment | 24 |
| Operators Included in Delay Forecasting | 25 |
| Logistic Regression Accuracy | 97.22% |
| Logistic Regression Recall | 92.16% |
| Logistic Regression ROC-AUC | 99.70% |
| Highest Baseline Investment Priority Score | 71.32 / 100 |
| Interactive Dashboard Pages | 6 |

Figures represent the historical datasets and analytical outputs used in this project rather than current live railway statistics.

---

## 🗂️ Data Source

The datasets were obtained from the official Office of Rail and Road (ORR) Data Portal.

🔗 [Office of Rail and Road Data Portal](https://dataportal.orr.gov.uk/)

### Datasets Used

- Train arrival punctuality
- Train cancellation statistics
- Delay minutes by operational cause
- Passenger journeys by railway operator
- Passenger compensation claims
- Compensation claims processing performance
- Station-level punctuality

The datasets contain multiple reporting periods and operational indicators, enabling historical trend analysis, operator comparisons and predictive modelling.

---

## 🛠️ Technology Stack

| Technology | Application |
|---|---|
| SQL Server | Database management, data extraction and integration |
| Python | Data cleaning, exploratory analysis and modelling |
| Pandas | Data manipulation and transformation |
| NumPy | Numerical calculations |
| Matplotlib & Seaborn | Statistical visualisation |
| SciPy | Statistical hypothesis testing |
| Scikit-learn | Machine learning and clustering |
| SHAP | Explainable AI and feature importance |
| XGBoost | Experimental predictive modelling |
| Power BI | Interactive dashboards and business reporting |
| DAX | KPI calculations and dynamic analytical measures |
| Power Query | Data transformation and preparation |
| Jupyter Notebook | Analytical experimentation and documentation |

---

## 🏗️ Project Architecture

```mermaid
flowchart TD
    A[ORR Railway Datasets] --> B[SQL Server Database]
    B --> C[Data Cleaning and Integration]
    C --> D[Exploratory Data Analysis]
    D --> E[Statistical Analysis]
    D --> F[Machine Learning]
    E --> G[Operator Segmentation]
    F --> H[Explainable AI - SHAP]
    G --> I[Investment Prioritisation]
    H --> J[Power BI Dashboard]
    I --> J
    J --> K[Business Insights and Recommendations]
```

---

## ⚙️ Data Engineering & Preparation

A structured SQL Server database was developed to consolidate railway datasets and support efficient analytical processing.

### Data Preparation

- Imported multiple railway datasets into SQL Server.
- Standardised railway operator names across datasets.
- Cleaned missing and inconsistent values.
- Converted reporting periods into appropriate date formats.
- Integrated operational and passenger-related datasets.
- Created calculated performance indicators.
- Prepared historical observations for statistical analysis.
- Developed machine learning datasets using chronological reporting periods.
- Exported analytical results for Power BI integration.

### Database Design

The analytical database incorporated dimension and fact tables to organise railway operators, reporting periods and performance indicators.

Key analytical entities included:

- Railway operators
- Reporting periods
- Train punctuality
- Train cancellations
- Operational delays
- Passenger journeys
- Compensation claims

---

## 🔍 Exploratory Data Analysis

Exploratory data analysis was conducted to identify historical trends, operational patterns and relationships between railway performance indicators.

### Areas Investigated

- Historical punctuality trends
- Cancellation rate distributions
- Operator-level performance differences
- Major operational delay causes
- Passenger journey trends
- Compensation claims and approval rates
- Relationships between reliability and passenger exposure
- Station-level punctuality performance

The findings informed subsequent statistical analysis, machine learning models and investment prioritisation.

---

## 📐 Statistical Analysis

### 1. Correlation Analysis

Correlation analysis was performed to investigate relationships between cancellation rates, moderate delays and severe delays.

| Variables | Correlation |
|---|---:|
| Cancellations vs 3–15 Minute Delays | 0.590 |
| Cancellations vs Delays Over 15 Minutes | 0.237 |
| Moderate Delays vs Severe Delays | 0.441 |
| Compensation Claims vs Cancellations | 0.469 |
| Compensation Claims vs Severe Delays | 0.231 |

### Key Finding

Cancellation rates demonstrated a stronger positive relationship with moderate delays than with severe delays.

Compensation claims were also more strongly associated with cancellations than with severe delays.

These relationships indicate potential operational improvement opportunities but do not establish causation.

### 2. Kruskal-Wallis Hypothesis Testing

A non-parametric Kruskal-Wallis test was conducted to determine whether railway operator performance distributions differed significantly.

- Null Hypothesis: Operator performance distributions do not differ.
- Alternative Hypothesis: At least one operator's performance distribution differs.
- Significance Level: 0.05
- P-value: 4.68 × 10⁻⁷⁶

**Conclusion:** The null hypothesis was rejected, providing strong evidence of statistically significant overall differences between railway operators.

Further pairwise testing would be required to identify specific statistically significant operator differences.

### 3. K-Means Clustering

K-Means clustering was applied to segment railway operators based on their operational reliability characteristics.

Clustering variables included:

- Average cancellation rate
- Average percentage of trains delayed by 3–15 minutes
- Average percentage of trains delayed by more than 15 minutes

| Cluster | Operators | Moderate Delays (%) | Severe Delays (%) | Cancellation Rate (%) |
|---|---:|---:|---:|---:|
| Cluster 0 | 10 | 8.35 | 0.72 | 2.43 |
| Cluster 1 | 6 | 20.00 | 8.49 | 3.41 |
| Cluster 2 | 8 | 17.36 | 2.90 | 4.15 |

The three clusters reveal distinct operational performance profiles, supporting targeted rather than uniform improvement strategies.

---

## 🤖 Machine Learning & Explainable AI

Three machine learning approaches were investigated to evaluate future railway disruption and passenger demand.

### Model 1 — Logistic Regression

#### Objective

Predict whether a railway operator is likely to experience high operational disruption in the following reporting quarter.

#### Input Features

- Percentage of trains arriving within 3 minutes
- Percentage of trains arriving within 15 minutes
- Quarterly cancellation percentage

#### Methodology

- Next-period target construction
- Training-based high-risk threshold
- Chronological train-test split
- Feature standardisation
- Logistic Regression classification
- Confusion matrix evaluation
- ROC-AUC analysis
- SHAP feature importance

#### Model Performance

| Evaluation Metric | Result |
|---|---:|
| Training Observations | 494 |
| Testing Observations | 144 |
| Accuracy | 97.22% |
| Recall | 92.16% |
| Precision | 100% |
| ROC-AUC | 99.70% |
| F1 Score | 95.92% |

#### Confusion Matrix

| Actual / Predicted | High Risk | Lower Risk |
|---|---:|---:|
| High Risk | 47 | 4 |
| Lower Risk | 0 | 93 |

The model correctly identified 47 out of 51 high-risk observations in the historical test dataset.

SHAP analysis identified 15-minute punctuality as the most influential feature in the model's predictions.

#### Business Application

The model demonstrates the potential to support early identification of vulnerable railway operators and proactive operational monitoring.

These results reflect historical test performance and should not be interpreted as guaranteed future predictive accuracy.

---

### Model 2 — Random Forest Regression

#### Objective

Forecast next-period operational delay minutes for railway operators using historical delay-cause information.

#### Input Features

- Network management delays
- Track-related delays
- Non-track asset delays
- Severe weather
- External disruption
- Traincrew-related delays
- Fleet-related delays
- Station-related delays
- Operational delays
- Other operator-related delay causes

#### Forecast Results

| Metric | Result |
|---|---:|
| Operators Forecasted | 25 |
| Total Predicted Delay Hours | 26,330 |
| Highest Predicted Operator Delay | 186,413 Minutes |

#### Top Five Operators by Predicted Delay

| Railway Operator | Predicted Delay Minutes |
|---|---:|
| Northern Trains | 186,413 |
| Greater Thameslink Railway | 174,487 |
| Great Western Railway | 163,586 |
| South Western Railway | 135,802 |
| Avanti West Coast | 114,978 |

#### Explainable AI

SHAP feature importance was used to investigate the operational factors contributing most strongly to model predictions.

Network management emerged as the most influential feature, followed by traincrew-related delays.

#### Business Application

The forecasting model provides an exploratory framework for identifying potential future disruption and supporting operational resource planning.

**Model Limitation:** Independent out-of-sample validation of the final forecasting model remains pending. Forecasts should support rather than replace managerial judgement.

---

### Model 3 — XGBoost Classification (Experimental)

#### Objective

Predict whether an operator's next-period passenger demand would exceed its historical high-demand threshold.

#### Feature Engineering

- Historical passenger journey volumes
- Lagged passenger journey features
- Rolling averages
- Quarterly percentage changes
- Annual percentage changes
- Calendar quarter
- Operator-level categorical features

#### Experimental Results

| Evaluation Metric | Result |
|---|---:|
| Accuracy | 73.12% |
| ROC-AUC | 66.67% |
| Precision | 64.29% |
| Recall | 23.68% |
| F1 Score | 34.62% |

Although the model demonstrated some predictive capability, its low recall indicated that a substantial proportion of high-demand observations were missed.

The model was therefore excluded from the final decision-support dashboard.

This experiment demonstrates the importance of evaluating machine learning models against business objectives rather than relying solely on accuracy.

---

## 💡 Investment Prioritisation Framework

A Multi-Criteria Decision Analysis (MCDA) framework was developed to identify railway operators that should be prioritised for operational improvement investment.

### Investment Criteria

| Criterion | Description | Baseline Weight |
|---|---|---:|
| Reliability Risk | 100 minus average 15-minute punctuality | 33.33% |
| Delay Burden | Total historical delay minutes | 33.33% |
| Passenger Exposure | Average passenger journey volume | 33.33% |

### Methodology

1. Aggregated performance indicators at operator level.
2. Calculated reliability risk.
3. Applied Min-Max normalisation to each criterion.
4. Converted criterion values to a common 0–100 scale.
5. Assigned equal baseline weights.
6. Calculated composite investment priority scores.
7. Ranked railway operators by their final scores.

### Investment Priority Formula

$$
Investment\ Score =
\frac{R \times W_r + D \times W_d + P \times W_p}
{W_r + W_d + W_p}
$$

Where:

- R = Normalised Reliability Risk
- D = Normalised Delay Burden
- P = Normalised Passenger Exposure
- Wr = Reliability Weight
- Wd = Delay Weight
- Wp = Passenger Exposure Weight

### Top Five Investment Priorities

| Rank | Railway Operator | Priority Score |
|---:|---|---:|
| 1 | Greater Thameslink Railway | 71.32 |
| 2 | Northern Trains | 49.75 |
| 3 | South Western Railway | 44.40 |
| 4 | Avanti West Coast | 43.87 |
| 5 | Great Western Railway | 42.96 |

### Dynamic What-If Analysis

Interactive Power BI What-If parameters allow users to modify the relative importance of each investment criterion.

Decision-makers can evaluate alternative scenarios, including:

- Reliability-focused investment
- Disruption-focused investment
- Passenger-focused investment
- Balanced investment

The dynamic ranking recalculates automatically based on the selected weights.

The framework represents a relative prioritisation tool rather than a direct estimate of financial returns or investment costs.

---

## 📊 Interactive Power BI Dashboard

The final Power BI report consists of six analytical pages, integrating descriptive, diagnostic, predictive and prescriptive analytics into a unified decision-support solution.

### 01 — Executive Performance

Provides a strategic overview of railway performance across key operational and passenger-related indicators.

**Key Features:**

- Cancellation rate
- Train punctuality
- Total passenger journeys
- Total delay minutes
- Historical punctuality trends
- Operator cancellation rankings
- Reliability versus passenger exposure

![Executive Performance](Images/performace.png)

---

### 02 — Reliability & Disruption Analysis

Investigates the underlying operational causes of railway disruption and identifies areas requiring improvement.

**Key Features:**

- Arrival punctuality distribution
- Delay cause analysis
- Cancellation trends
- Decomposition tree
- Operator-level delay cause matrix
- Station punctuality rankings

![Reliability and Disruption](Images/Reliablity.png)

---

### 03 — Passenger Impact & Compensation

Evaluates the relationship between railway performance, passenger demand and compensation claims.

**Key Features:**

- Passenger journey trends
- Total compensation claims
- Claims approval rates
- Claims processing performance
- Compensation claims versus cancellations
- Operator-level passenger and compensation comparisons

![Passenger Impact](Images/impact.png)

---

### 04 — Statistical Insights & Operator Segmentation

Transforms statistical findings into interactive visualisations that support evidence-based operational decisions.

**Key Features:**

- Correlation matrix
- Reliability relationship analysis
- Operator performance distributions
- Kruskal-Wallis hypothesis testing
- K-Means operator segmentation
- Cluster performance profiles

![Statistical Insights](Images/statistics.png)

---

### 05 — Predictive Analytics & Explainable AI

Integrates machine learning results into an interactive analytical dashboard using bookmark-based model navigation.

#### Logistic Regression — Operational Risk Classification

**Key Features:**

- Model evaluation KPIs
- Operator risk classification
- Quarterly risk probability heatmap
- Confusion matrix
- SHAP feature importance

![Logistic Regression](Images/ai.png)

#### Random Forest — Delay Forecasting

**Key Features:**

- Predicted delay hours
- Operator-level delay forecasts
- Forecasting coverage
- SHAP feature importance
- Management recommendations
- Model limitations

![Random Forest](Images/predic.png)

---

### 06 — Investment Prioritisation & Recommendations

Provides an interactive decision-support framework for prioritising operational improvement investment.

**Key Features:**

- Baseline investment priority ranking
- Reliability risk versus passenger exposure
- Investment score decomposition
- Dynamic What-If parameters
- Scenario-based investment rankings
- Management recommendations

![Investment Prioritisation](Images/recom.png)

---

## 🔑 Key Business Findings

### 1. Railway Reliability Requires Targeted Improvement

Statistically significant differences between operators and distinct performance clusters indicate that operational improvement strategies should be tailored to individual operator characteristics.

### 2. Moderate Delays Are Associated with Cancellations

Cancellation rates demonstrate a stronger relationship with moderate delays than severe delays, highlighting the importance of monitoring recurring operational inefficiencies.

### 3. Cancellations Are Associated with Passenger Compensation

Compensation claims demonstrate a stronger correlation with cancellations than with severe delays, indicating that service cancellations deserve particular attention when evaluating passenger impact.

### 4. Higher Passenger Demand Does Not Necessarily Mean Poorer Reliability

Great Western Railway handled approximately 1.32 billion passenger journeys while maintaining a lower cancellation rate than Avanti West Coast within the analysed dataset.

This demonstrates the importance of evaluating passenger exposure alongside operational reliability.

### 5. Machine Learning Can Support Proactive Monitoring

The Logistic Regression model identified 92.16% of high-risk observations in the historical test dataset, demonstrating potential for early operational risk identification.

### 6. Investment Priorities Depend on Strategic Objectives

Greater Thameslink Railway leads the baseline investment ranking, while adjustable criterion weights enable decision-makers to evaluate alternative resource allocation strategies.

---

## 📋 Business Recommendations

- Prioritise operational improvement assessments for high-ranking railway operators.
- Investigate network management and traincrew-related disruption.
- Monitor recurring moderate delays alongside severe disruption.
- Reduce avoidable cancellations to improve passenger experience.
- Develop targeted reliability strategies for different operator clusters.
- Use predictive risk indicators to support proactive operational monitoring.
- Incorporate passenger exposure when allocating improvement resources.
- Conduct scenario analysis before finalising investment decisions.
- Independently validate forecasting models before operational deployment.

---

## ⚠️ Project Limitations

- The analysis relies on historical publicly available railway datasets.
- Different datasets may contain different reporting frequencies and coverage periods.
- Correlation does not establish causation.
- Operator-level aggregation may conceal route-specific performance differences.
- Historical machine learning performance does not guarantee future accuracy.
- The final Random Forest forecasting model requires independent validation.
- The experimental XGBoost model demonstrated insufficient recall for practical deployment.
- Investment rankings depend on the selected criteria and assigned weights.
- Actual investment costs, implementation feasibility and financial returns were not incorporated into the prioritisation framework.

---

## 🚀 Future Enhancements

- Automated ORR data ingestion and refresh pipelines
- Independent Random Forest model validation
- Improved passenger demand forecasting
- Time-series forecasting with advanced temporal models
- Route-level operational risk prediction
- Additional financial and investment cost indicators
- Cost-benefit analysis for operational improvements
- Enhanced model monitoring and performance tracking
- Automated railway performance alerts

---

## 🎓 Skills Demonstrated

### Data Engineering

- SQL database management
- Data extraction and transformation
- Multi-source data integration
- Data cleaning and preparation
- Analytical data modelling

### Statistical Analysis

- Exploratory data analysis
- Correlation analysis
- Hypothesis testing
- Non-parametric statistical testing
- K-Means clustering
- Performance segmentation

### Machine Learning

- Logistic Regression
- Random Forest Regression
- XGBoost classification
- Feature engineering
- Chronological train-test splitting
- Model evaluation
- Explainable AI using SHAP

### Business Intelligence

- Power BI dashboard development
- DAX calculations
- Power Query
- KPI development
- Interactive visualisation
- Bookmark navigation
- What-If parameter analysis
- Business storytelling

### Business Analytics & Decision Science

- Operational performance analysis
- Risk assessment
- Multi-Criteria Decision Analysis
- Investment prioritisation
- Scenario analysis
- Evidence-based decision-making
- Strategic business recommendations

---

## 👨‍💻 About the Author

### Deep Parulekar

MSc Business Analytics and Decision Science — University of Leeds

Microsoft Certified: Power BI Data Analyst Associate (PL-300)

Microsoft Office Specialist: Excel Associate

Passionate about transforming complex datasets into actionable business insights through data analytics, business intelligence, statistical modelling and machine learning.

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/deep-parulekar-a38942284/)

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/deepp18)

---

## 🙏 Acknowledgements

- Office of Rail and Road (ORR) for providing publicly accessible railway datasets.
- Microsoft Power BI for interactive business intelligence and reporting.
- The Python open-source community for statistical analysis and machine learning libraries.

---

⭐ If you found this project interesting or useful, consider giving this repository a star.

**Turning railway performance data into actionable operational intelligence.**
