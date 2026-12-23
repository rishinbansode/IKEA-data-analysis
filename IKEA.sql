
-- Combined both table into one table 
CREATE TABLE retail_combined AS 

SELECT invoice , stock_code , description , quantity ,
to_timestamp(invoice_date , 'DD-MM-YYYY HH24:MI') AS invoice_date ,
price , customer_id , country 
from raw_online_retail_page1

union all

SELECT invoice , stock_code , description , quantity ,
to_timestamp(invoice_date , 'DD-MM-YYYY HH24:MI') AS invoice_date ,
price , customer_id , country 
from raw_online_retail_page2

-- Check missing customer id
select count(*) from retail_combined 
where customer_id is null

-- Check negative or zero qunatity
select count(*) from retail_combined 
where quantity <= 0

-- Check duplicate values 

select invoice , stock_code , description , quantity , invoice_date , price , customer_id , country,
count(*) as duplicate_no
from retail_combined
group by invoice , stock_code , description , quantity , invoice_date , price , customer_id , country
having count(*) > 1

--Removed duplicate

create table retail_cleaned as
select * 
from (
   select * ,
   row_number() over(
      partition by invoice , stock_code , description , quantity , invoice_date , price , customer_id , country
   ) as row_no
   from retail_combined   
) as t
where row_no = 1;


select * from retail_cleaned




















