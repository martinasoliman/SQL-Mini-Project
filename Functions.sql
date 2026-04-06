

use ITI
--- Q1. scalar function take date and return month
create function Date_function (@date date) 
returns int

begin 
	
	return month(@date)

end;

select dbo.Date_function('2002-03-12') as month_of_date



--Q2. multivalued function takes 2 numbers retern the even values bet them 
create or alter function even_numbers(@num1 int , @num2 int)
returns @t table
( value int)
as 
begin
	declare @i int = @num1 
	while @i <= @num2

	begin 
		if @i %2 = 0
		begin 
			insert into @t(value) values (@i)
		end
		set @i = @i +1
	end 
	return
end;

select * from even_numbers(5,10)

---Q3. inline function take st_id and return  el dname  & el fullname---
create or alter function students(@id int)
returns table
as 
return (
	select d.Dept_Name , s.st_fname + ' ' + s.st_lname as full_name
	from Student s join Department d
	on s.Dept_Id = d.Dept_Id
	where s.St_Id = @id
);

select * from students(5)


---Q4. scalar function takes st_id & returm messages---
create or alter function prompt(@st_id int)
returns varchar(50)
begin 

	declare @status varchar(50);

	select @status =
		case
			when st_fname is null and st_lname is null then 'First name & Last name are null'
			when st_fname is null  then 'First name is null'
			when  st_lname is null then 'Last name is null'
			else 'First name & Last name are not null'
		end  
	from Student
	where st_id = @st_id;

	return @status;

end;

select dbo.prompt(14)


--Q5. inline function takes manage_id return dept_name , manager_name , hire_date--
use Company_SD
create or alter function manager_details(@id int)
returns table
as 
return 
(
	select d.Dname, concat(e.Fname , ' ' , e.Lname) as manager_full_name , d.[MGRStart Date] 
	from Departments d  
	join employee e 
	on e.ssn = d.MGRSSN
	where e.ssn = @id
);
select * from manager_details(512463)



--Q6. multivalued function takes string return info 
create or alter function find_name(@string varchar(20))
returns @t table 
(	
	name varchar(50)
)
as
begin
	if @string ='first name' 
	insert into @t 
	select isnull(st_fname , 'N/A') from student 
	else if @string = 'last name'
	insert into @t 
	select isnull(st_lname , 'N/A')from student
	else if @string = 'full name'
	insert into @t
	select isnull(st_fname , 'N/A') + ' ' + isnull(st_lname , 'N/A') AS full_name FROM student;
	return
	

end


select * from find_name('first name')
select * from find_name('last name')
select * from find_name('full name')

--Q7. Display Course Name , Student Full Name with Grade In each course with name of leading student and lag student in each course --
use ITI
select * from student 
select * from Stud_Course
select* from Course

select 
	c.Crs_Name , 
	concat(s.st_fname , '' ,s.st_lname)as student_full_name , 
	sc.Grade,
	lead(s.st_fname + '' +s.st_lname) over(partition by c.crs_name order by sc.grade desc) as NextStudent , 
	lag(s.st_fname + '' +s.st_lname) over(partition by c.crs_name order by sc.grade desc) as PreviousStudent  
from  student s 
join Stud_Course sc 
on s.st_id = sc.St_Id
join course c
on sc.Crs_Id = c.Crs_Id
order by c.crs_name , grade desc 