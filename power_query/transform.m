// ============================================================================
// Power Query M Script — IBM HR Employee Attrition ETL
// Paste into Power BI Desktop -> Transform Data -> Advanced Editor
// ============================================================================

let
    Source = Csv.Document(
        File.Contents("E:\Projects\Imarticus\Power_BI Project 1\data\hr_attrition_raw.csv"),
        [Delimiter=",", Columns=35, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    ChangedTypes = Table.TransformColumnTypes(PromotedHeaders, {
        {"Age", Int64.Type}, {"Attrition", type text}, {"BusinessTravel", type text},
        {"DailyRate", Int64.Type}, {"Department", type text}, {"DistanceFromHome", Int64.Type},
        {"Education", Int64.Type}, {"EducationField", type text}, {"EmployeeCount", Int64.Type},
        {"EmployeeNumber", Int64.Type}, {"EnvironmentSatisfaction", Int64.Type},
        {"Gender", type text}, {"HourlyRate", Int64.Type}, {"JobInvolvement", Int64.Type},
        {"JobLevel", Int64.Type}, {"JobRole", type text}, {"JobSatisfaction", Int64.Type},
        {"MaritalStatus", type text}, {"MonthlyIncome", Int64.Type}, {"MonthlyRate", Int64.Type},
        {"NumCompaniesWorked", Int64.Type}, {"Over18", type text}, {"OverTime", type text},
        {"PercentSalaryHike", Int64.Type}, {"PerformanceRating", Int64.Type},
        {"RelationshipSatisfaction", Int64.Type}, {"StandardHours", Int64.Type},
        {"StockOptionLevel", Int64.Type}, {"TotalWorkingYears", Int64.Type},
        {"TrainingTimesLastYear", Int64.Type}, {"WorkLifeBalance", Int64.Type},
        {"YearsAtCompany", Int64.Type}, {"YearsInCurrentRole", Int64.Type},
        {"YearsSinceLastPromotion", Int64.Type}, {"YearsWithCurrManager", Int64.Type}
    }),
    // Drop zero-variance constant columns
    RemovedConstants = Table.RemoveColumns(ChangedTypes, {"EmployeeCount", "Over18", "StandardHours"}),
    // Add binary AttritionFlag
    AddedAttritionFlag = Table.AddColumn(RemovedConstants, "AttritionFlag", each if [Attrition] = "Yes" then 1 else 0, Int64.Type),
    // Add AgeGroup
    AddedAgeGroup = Table.AddColumn(AddedAttritionFlag, "AgeGroup", each
        if [Age] <= 25 then "18-25"
        else if [Age] <= 35 then "26-35"
        else if [Age] <= 45 then "36-45"
        else if [Age] <= 55 then "46-55"
        else "56+", type text),
    // Add TenureBand
    AddedTenureBand = Table.AddColumn(AddedAgeGroup, "TenureBand", each
        if [YearsAtCompany] < 1 then "<1 Yr"
        else if [YearsAtCompany] <= 3 then "1-3 Yrs"
        else if [YearsAtCompany] <= 6 then "4-6 Yrs"
        else if [YearsAtCompany] <= 10 then "7-10 Yrs"
        else "10+ Yrs", type text),
    // Add IncomeBand
    AddedIncomeBand = Table.AddColumn(AddedTenureBand, "IncomeBand", each
        if [MonthlyIncome] < 3500 then "<$3.5K"
        else if [MonthlyIncome] <= 6500 then "$3.5K-$6.5K"
        else if [MonthlyIncome] <= 10000 then "$6.5K-$10K"
        else "$10K+", type text)
in
    AddedIncomeBand
