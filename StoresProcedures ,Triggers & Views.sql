--Q1. Create a stored procedure without parameters to show the number of students per department name.[use ITI DB] -- 
use ITI
create or alter procedure get_students_number
as 
begin 
	select count(s.st_id) as total_students , d.Dept_Name
	from student s
	join department d
	on s.Dept_Id = d.Dept_Id
	group by d.dept_name 
	order by count(s.st_id) desc
end;
exec get_students_number
--select * from Student
--select * from Department

--Q2. Create a stored procedure that will check for the # of employees in the project p1 if they are more than 3 print message to the user “'The number of employees in the project p1 is 3 or more'” if they are less display a message to the user “'The following employees work for the project p1'” in addition to the first name and last name of each one. [Company DB]
use Company_SD
create or alter procedure check_employees 
as 
begin 
	declare @empCount int;

	select @empCount = count(*)
	from employee e 
	join Project p 
	on e.Dno = p.Dnum
	where p.Pname = 'AL Solimaniah'

	if @empCount >=3
	begin 
		print 'The number of employees in the project AL Solimaniah is 3 or more'
	end 

	else 
	begin 
		print 'The following employees work for the project AL Solimaniah'
		select e.fname , e.lname 
		from employee e
		join project p 
		on e.Dno = p.Dnum
		where p.pname = 'AL Solimaniah'
	end
end;
go 
exec check_employees

select * from employee 
select * from Project


--Q3. Create a stored procedure that will be used in case there is an old employee has left the project and a new one become instead of him. The procedure should take 3 parameters (old Emp. number, new Emp. number and the project number) and it will be used to update works_on table. [ Company DB ]
create or alter procedure updated_employee
	@old_emp int , 
	@new_emp int ,
	@project_no int 
as 
begin 
	if not exists (
		select 1 
		from works_for 
		where essn = @old_emp and pno = @project_no
		)
	begin 
		print ' old employee does not  exist '
		return ; 
	end 
	if not exists (
		select 1 
		from employee 
		where ssn = @new_emp 
		)
	begin 
		print ' new  employee does not  exist '
		return;
	end
	if  exists (
		select 1 
		from works_for 
		where essn = @new_emp and pno = @project_no
		)
	begin 
		print ' new  employee is already  exist '
		return ; 
	end 
	update works_for 
	set essn= @new_emp
	where essn = @old_emp and pno = @project_no
	print 'updated successfully !';
end ;
go
exec updated_employee
	@old_emp = 112233 , 
	@new_emp = 123 , 
	@project_no = 100

exec updated_employee
	@old_emp = 112233 , 
	@new_emp = 968574 , 
	@project_no = 100
select * from works_for


--Q4. add column budget in project table and insert any draft values in it then then Create an Audit table--

alter table project 
add budget int
go 

update project 
set budget = case Pnumber
				when 100 then 500
				when 200 then 1000
				when 300 then 1500
				else 2000
			end;
go


create table Budget_audit(
	ProjectNo int ,
	UserName varchar(20),
	ModifiedDate date ,
	Budget_old int,
	Budget_new int
)

create or alter procedure UpdateProjectBudget 
	@ProjectNo int , 
	@NewBudget int , 
	@UserName varchar(20)
as 
begin 
	declare @OldBudget int 
	select @OldBudget = budget
	from project 
	where pnumber = @ProjectNo


	if @OldBudget <> @NewBudget
	begin 
		update Project 
		set budget = @NewBudget
		where pnumber = @ProjectNo

		insert into Budget_audit(ProjectNo , UserName , ModifiedDate , Budget_old , Budget_new)
		values (@ProjectNo , @UserName , GETDATE() , @OldBudget , @NewBudget)

		print 'Budget updated successfully!'
	end 
	else 
	begin 
		print 'No change happen'
	end 
end ;
go 
exec UpdateProjectBudget
	@ProjectNo = 200 , 
	@NewBudget = 5000000 ,
	@UserName = 'Tina';

exec UpdateProjectBudget
	@ProjectNo = 700 , 
	@NewBudget = 2000 ,
	@UserName = 'Tina';

select * from Project
select * from Budget_audit

--Q5. Create a trigger to prevent anyone from inserting a new record in the Department table [ITI DB]“Print a message for user to tell him that he can’t insert a new record in that table” 
use ITI
create or alter trigger PreventInsert
on department
instead of insert 
as 
begin 
	print'SORRY ! you can not insert a new row in this table'
end;
go


insert into Department(Dept_Name , Dept_Location)
values ('DE' , 'cairo')

--Q6. 6. Create a trigger that prevents the insertion Process for Employee table in April [Company DB].
-- !!! THIS QUESTION IS UPDATED AFTER WRITTING  SCRIPT !!! --
use Company_SD
create or alter trigger NoMarchInsertion 
on employee
after insert 
as 
begin 
	if month(getdate()) = 4 --I let it april to execute the function (the opposite of the function ) --
	begin 
		rollback;
		print'SORRY ! you can not insert a new row in this table in March '
	end ;
end ;
go

insert into employee (fname ,ssn,bdate , dno)
values ('Tina' , 852459 , 12-3-2025 , 20)

--Q7. Create a trigger on student table after insert to add Row in Student Audit table (Server User Name , Date, Note) where note will be “[username] Insert New Row with Key=[Key Value] in table [table name]”
use ITI

	CREATE TABLE StudentAudit (
    ServerUserName NVARCHAR(50),
    Date DATETIME,
    Note NVARCHAR(200)
);

create or alter trigger InsertStudentTable
on student
after insert 
as 
begin 

	insert into StudentAudit (ServerUserName , Date , Note)
	select 
		SUSER_NAME() , 
		GETDATE() , 
		SUSER_NAME () 
		+ 'Insert New Row with Key =' 
		+ cast(i.st_id as varchar(20)) 
		+ ' in student table'
	from inserted i ;
end ;
select * from Student
SELECT * FROM StudentAudit

insert into student (st_id , st_fname )
values (76 , 'Tina' )


--Q8. Create a trigger on student table instead of delete to add Row in Student Audit table (Server User Name, Date, Note) where note will be“ try to delete Row with Key=[Key Value]”
create or alter trigger DeleteStudentTable
on student
instead of delete 
as 
begin 

	insert into StudentAudit (ServerUserName , Date , Note)
	select 
		SUSER_NAME() , 
		GETDATE() , 
		SUSER_NAME () 
		+ ' try to delete Row with Key='
		+ cast(d.st_id as varchar(20)) 
		+ ' in student table'
	from deleted d  ;
end ;
select * from Student
SELECT * FROM StudentAudit

delete from student 
where st_id = 76; 