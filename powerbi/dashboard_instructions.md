# Power BI Desktop Construction Guide

> **Note on File Status:** Power BI Desktop (`.pbix`) files are proprietary binary archives created by the Windows Power BI Desktop GUI; no `.pbix` binary is fabricated in this repository. Follow this step-by-step guide with `datasets/cleaned_student_data.csv`, `powerbi/data_model.md`, and `powerbi/dax_measures.md` to build the complete 4-page dashboard in ~20 minutes.

---

## 1. Data Import & Preparation

1. Open **Microsoft Power BI Desktop**.
2. Click **Home ➔ Get Data ➔ Text/CSV** and select `datasets/cleaned_student_data.csv`.
3. Click **Transform Data** to verify column data types in Power Query:
   - `student_id`, `student_name`, `department`, `subject`, `exam_status`, `student_grade`, `student_pass_status`, `attendance_status`: **Text**
   - `semester`, `maximum_marks`, `total_classes`, `attended_classes`, `student_rank`, `student_dense_rank`: **Whole Number**
   - `marks_obtained`, `subject_percentage`, `attendance_percentage`, `student_overall_percentage`: **Decimal Number**
4. Click **Close & Apply**.
5. Add the `Grade Sort Order` calculated column from `powerbi/data_model.md` and sort `student_grade` by `Grade Sort Order`.
6. Create a `_Measures` table (**Home ➔ Enter Data**) and add all DAX measures from `powerbi/dax_measures.md`.

---

## 2. Global Slicers & Navigation

Place a consistent left/top slicer panel across all 4 pages (using **View ➔ Sync slicers** so selections carry across pages):
- **Department** (`department`) — Dropdown or horizontal tile
- **Semester** (`semester`) — Horizontal tile (`3`, `4`)
- **Subject** (`subject`) — Searchable dropdown
- **Grade** (`student_grade`) — Dropdown (`A+`, `A`, `B`, `C`, `D`, `F`, `AB`)

Add **Page Navigator** buttons at the top (**Insert ➔ Buttons ➔ Navigator ➔ Page Navigator**) for clean switching between the 4 pages.

---

## 3. Page-by-Page Layout & Visuals

### PAGE 1: Executive Overview
- **Top KPI Card Row (5 Cards):**
  1. `Total Students`
  2. `Average Marks` (suffix `%`)
  3. `Pass Rate` (formatted `%`)
  4. `Average Attendance` (suffix `%`)
  5. `Absent Students` (plus subtitle/callout card for `Topper`)
- **Main Visuals:**
  - **Clustered Column Chart:** *Grade Distribution* — X-axis: `student_grade`, Y-axis: `Total Students`, Data Labels: On.
  - **Clustered Bar Chart:** *Department-Wise Average Marks & Attendance* — Y-axis: `department`, X-axis: `Average Marks` & `Average Attendance`.
  - **Donut Chart:** *Attendance Eligibility Breakdown* — Legend: `attendance_status`, Values: `Total Students`.

### PAGE 2: Academic Performance
- **Clustered Bar Chart (Drill-Down Enabled):** *Subject-Wise Average Marks*
  - Axis: `department` ➔ `semester` ➔ `subject` (hierarchy drill-down)
  - Values: `Average Marks`
- **Clustered Column Chart:** *Department-Wise Performance* (`department` vs `Average Marks` and `Pass Rate`)
- **Stacked Column Chart:** *Grade Distribution by Department* (`department` on X-axis, `student_grade` on Legend, `Total Students` on Y-axis)
- **Horizontal Bar Chart:** *Top 10 Students*
  - Y-axis: `student_name`, X-axis: `student_overall_percentage` (Max)
  - Visual-level filter: `student_rank <= 10` (includes tied students transparently)
- **Table Visual:** *Student Ranking Leaderboard*
  - Columns: `student_rank`, `student_dense_rank`, `student_id`, `student_name`, `department`, `semester`, `student_overall_percentage`, `student_grade`

### PAGE 3: Attendance Analysis
- **Top KPI Cards:** `Average Attendance`, `Low Attendance Count`, `Total Students`
- **Table Visual:** *Low Attendance Students (<75%)*
  - Visual filter: `attendance_status = "Low Attendance (<75%)"`
  - Columns: `student_id`, `student_name`, `department`, `semester`, `attended_classes`, `total_classes`, `attendance_percentage`, `student_overall_percentage`, `student_grade`
  - Conditional formatting on `attendance_percentage`: Red `< 60%`, Amber `60%–74.99%`.
- **Histogram / Binned Column Chart:** *Attendance Distribution* (Create 10%-bin group on `attendance_percentage` vs `Total Students`)
- **Clustered Column Chart:** *Department-Wise Attendance* (`department` vs `Average Attendance`)
- **Scatter Chart:** *Attendance vs Marks Comparison*
  - Details: `student_id`
  - X-axis: `Student Attendance %`
  - Y-axis: `student_overall_percentage` (Max)
  - Legend: `department`
  - Add a **Constant Reference Line** on X-axis at `75` labeled `75% Minimum Threshold`.

### PAGE 4: Student Details
- **Summary Card Strip:** Selected `Topper`, `Average Marks`, `Average Attendance`, `Pass Rate`
- **Detailed Matrix / Table Visual:**
  - Rows / Columns: `student_id`, `student_name`, `department`, `semester`, `subject`, `marks_obtained`, `exam_status`, `Student Attendance %`, `student_grade`, `student_rank`
  - Enable **Drill-through** from Pages 2 & 3 (`student_id` as drill-through field) so clicking any student opens their complete subject-by-subject breakdown on Page 4.

---

## 4. Custom Tooltips

Create a hidden report page named `Tooltip_Student` (**Page Information ➔ Allow use as tooltip = On**, Canvas size = Tooltip):
- Display `student_name`, `student_id`, `department`, `semester`, `student_overall_percentage`, `Student Attendance %`, `student_grade`, and `student_rank`.
- Assign `Tooltip_Student` to the Scatter Chart (Page 3), Top 10 Students chart (Page 2), and Department charts (Page 1 & 2).
