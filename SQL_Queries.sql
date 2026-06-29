==================================================================
---Important Insights
================================================================

-- Query1 :Highest 3 paid employees from each department
select*
from(
	select
	Department,
	EmployeeNumber,
	MonthlyIncome,
	row_number() over(partition by Department order by MonthlyIncome desc ) as rnk
	from HR_Employees)t
where rnk <=3;

--Query 2: Lowest 3 paid employee  in each department

with cte1 as (
	select
	EmployeeNumber,
	MonthlyIncome,
	Department,
	rank() over (partition by department order by MonthlyIncome ) as rnk 
	from HR_Employees
	)

select*
from cte1
where rnk<=3;

---Query 3: Overall Attrition Rate of the company

select
cast (sum(
case when attrition = 'yes' then 1 
else 0 end)*100.0/count(*) as decimal(10,2)) as Attrition_Rate;


---Query 4:  Analyze the Impact of   monthly income   on  attrition rate.
 
 with cte2 as (
	 select*,
	 case when monthlyincome between 1000 and 5000 then 'Low Income'
	 when MonthlyIncome between 5001 and 12000 then 'Medium income'
	 else 'High income' end as income_distribution
	 from HR_Employees
 )

 select
	 income_distribution,
	 cast(round(sum(
	 case when attrition = 'Yes' then 1 
	 else 0 end)*100.0/count(*) ,2) as float)as attrition_rate
	 from cte2 
	 group by income_distribution
	 order by attrition_rate desc;


--Query 5: Analyze the Impcat of  Experience on  Salary 

Select
Experience_Year,
avg(monthlyincome) as monthly_income
from 
(select *, 
Case 
 When Yearsatcompany between 0 and 5 then '0-5 Years(Entry Level)'
 when yearsatcompany between 6 and 10 then '6-10 Years(Early Career)'
 When yearsatcompany between 11 and 20 then '11-20 Years(Mid Career)'
 Else '21+ Years(Senior)'
 End  as Experience_Year
 From HR_Employees)t
group by Experience_Year
order by  monthly_income desc ;

---Query 6 :Which Department has the highest number of employees?

select
Department,
count(*) as number_of_employees
from hr_employees
group by department
order by number_of_employees desc;





---Query 7: Analyze the Impact of  Job Satisfaction on performance rating 

select  
	case 
	when JobSatisfaction = 1 then 'Low'
	when JobSatisfaction = 2 then 'Medium'
	when JobSatisfaction= 3 then 'High'
	else 'Very High' 
	end as JobSatisfaction,
	Performancerating,
	count(*) as Employees_count
from HR_Employees
group by JobSatisfaction,Performancerating
order by JobSatisfaction,Performancerating;

--Query 8: Analyze the Impact of   Performance Rating on  Attrition rate

select
PerformanceRating,
cast(sum(
case when attrition = 'yes' then 1
else 0 end)*100.0/count(*) as decimal(10,2)) as Attriton_Rating
from HR_Employees
group by PerformanceRating
order by attriton_rating desc;

---Query 9: Analyze the Impact of Training Time on Performance Rating

select 
TrainingTimesLastYear,
PerformanceRating,
count(*) as Number_of_Employees
from HR_Employees
group by TrainingTimeslastYear,PerformanceRating
order by TrainingTimeslastYear,PerformanceRating;

--Query 10: Analyze the Impact of  Job Role  on Job Satisfaction

select 
JobRole,
	case 
	when JobSatisfaction = 1 then 'Low'
	when JobSatisfaction= 2 then 'medium'
	when JobSatisfaction = 3 then 'High'
	else 'Very High'
end as JobSatisfaction,
count(*)  as number_of_employees
from HR_Employees
group by JobRole,JobSatisfaction
order by JobRole;


--Query 11: Analyze the Impact of  Job Satisfaction on Attrition Rate 

select
	case 
	  when JobSatisfaction= 1 then 'Low'
	  when JobSatisfaction = 2 then 'Medium'
	  when JobSatisfaction = 3 then 'High'
	  else 'Very High'
	End as jobSatifaction,
	cast(
	sum(
	case when attrition = 'yes' then 1
	else 0 end) *100.0 / count(*)  as decimal (10,3))as Attrition_Rate
	from HR_Employees
	group by JobSatisfaction
	order by Attrition_Rate desc;

--Query 12 :Analyze the Impact of  Experience on  Performance Rating 
Select
  Experience_Year,
  Performancerating,
  count(EmployeeNumber) as Number_of_employees
from 
	(select *, 
	Case 
	 When Yearsatcompany between 0 and 5 then '0-5 Years(Entry Level)'
	 when yearsatcompany between 6 and 10 then '6-10 Years(Early Career)'
	 When yearsatcompany between 11 and 20 then '11-20 Years(Mid Career)'
	 Else '21+ Years(Senior)'
	 End  as Experience_Year
	 From HR_Employees)t
	group by Experience_Year  ,Performancerating 
	order by Experience_Year  , Performancerating;


--Query 13:Find top 5 employees from each department who have not promoted for long time
select
	EmployeeNumber,
	Department,
	JobRole,
	YearsSinceLastPromotion,
	rnk 
from(
	select*,
	Row_number() over ( partition by department order by  YearsSinceLastPromotion desc) as rnk
	from HR_Employees
	)t
where rnk <=5;

--Query 14:Fetch next 5 employees with highest salary

select
Age,
department,
jobrole,
employeenumber,
MonthlyIncome
from HR_Employees 
order by MonthlyIncome desc
offset 5 rows
fetch next 5 rows only;

--Query 15: Analyze the Impact of  Distance from home of employees on Attrition Rate.
with cte3 as(
select *,
  case 
   when DistanceFromHome between 1 and 7 then ' 1-7 KM '
   when DistanceFromHome between 8 and 15 then '8-15 KM'
   when DistanceFromHome between 16 and 24 then  '16-24 KM'
   else '24+ KM' end  as distance_from_office
from HR_Employees)

select
distance_from_office,
cast(
sum(
case when attrition ='yes' then 1
else 0 end )*100.0/count(*) as decimal(10,2) ) as Attrition_Rate
from cte3
group by distance_from_office
order by Attrition_Rate desc;


--Query 16: Which employees have performance rating above average?
select
EmployeeNumber,
Department,
JobRole,
YearsAtCompany,
Age ,
PerformanceRating
from HR_Employees
where performancerating> (select 
                         avg(performancerating) 
						 from HR_Employees
						 );

--Query 17: Which Age group has the highest nummber of employees?
with cte4 as (
select*, 
	case
	when age between 18 and 30 then '18-30'
	when age between 31 and 40 then '31-40'
	when age between 41 and 50 then '41-50'
	else '50+' end as Age_group
from HR_Employees)
	select
	Age_group,
	count(*) as number_of_employees
	from cte4
	group by Age_group
	order by number_of_employees desc;

--Query 18 : Which employees are eligible for promotion
--(Criteria: Year At Company at least 15 ,
--Performance Rating higher than average  rating , 
--Education level at least 3

select
Age,
EmployeeNumber,
Department,
JobRole,
EducationField,
Gender ,
MaritalStatus
from HR_Employees
where  YearsAtCompany >=15 
AND PerformanceRating > (select avg(performancerating ) from HR_Employees)
AND  Education >=3;


--Query 19:  which department has the highest attrition rate?

select
department,
cast (sum(
case when attrition = 'yes' then 1 
else 0 end)*100.0/count(*) as decimal(10,2)) as Attrition_Rate
from HR_Employees
group by Department
order by Attrition_Rate desc;



--Query 20: Analyze the Impact of  marital status of empployee on  attrition rate 

select
MaritalStatus,
cast (sum(
case when attrition = 'yes' then 1 
else 0 end)*100.0/count(*) as decimal(10,2)) as Attrition_Rate
from HR_Employees
group by maritalstatus
order by Attrition_Rate desc;


--Query 21: Analyze the Impact of  Over Time on attrition rate

select
OverTime,
round(cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_Rate
from HR_Employees
group by OverTime;

--Query 22:Analyze the Impact of Age Group on Attition rate 

with age_grp as (
  select*,
	case 
	 when age between 18 and 28 then '18-28 Age'
	 when age between 29 and 38 then '29-38 Age'
	 when age between 39 and 50 then '39-50 Age'
	 else '50+ Age' end  as Age_group
 from HR_Employees
 )
select
Age_group,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_Rate
from age_grp
group by  Age_group
order by attrition_rate desc;

--Query 23: Analyze Attrition by Job Role

select
JobRole,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_Rate
from HR_Employees
group by JobRole
order by Attrition_Rate desc;

--Query 24 : Is Attrtion rate higher due to not getting promotion for long time ?

With promotiontime as (
select *,
case 
when YearsSinceLastPromotion between 0 and 5 then '0-5 Year'
when YearsSinceLastPromotion between 6 and 10 then '6-10 Year'
else '10+ Year ' 
End  as Years_since_last_promotion
from HR_Employees
)
select
Years_since_last_promotion,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as attrition_rate
from promotiontime
group by Years_since_last_promotion
order by  attrition_rate desc;

--Query 25: which education field has the highest attrition rate?

select 
educationfield,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_rate
from HR_Employees
group by educationfield
order by  Attrition_rate desc;


--Query 26: Analyze the Impact of  Work Life Balance of employees on  attrition rate ?

with worklifebalance as (
select *,
	Case 
	when WorkLifeBalance = 1 then 'Bad'
	when WorkLifeBalance = 2 then 'Good'
	when WorkLifeBalance = 3 then 'Better'
	else 'Best'
	End as Work_Life_Balance
from HR_Employees
)
select
Work_Life_Balance,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_rate
from worklifebalance 
group by Work_Life_Balance
order by Attrition_rate desc;


--Query 27: Analyze the Impact of Job Involvement on Attrition rate?

with jobinvolvement as (
select*,
	case 
	when JobInvolvement = 1 then 'Low'
	when JobInvolvement=2 then 'Medium'
	when JobInvolvement = 3 then 'High'
	else 'Very High'
	end as Job_Involvement
from HR_Employees
)
select
Job_Involvement,
round(
cast(sum(
case when attrition = 'yes' then 1
else 0  end )*100.0 / count(*) as float),2) as Attrition_rate
from jobinvolvement
group by Job_Involvement
order by Attrition_rate desc;
