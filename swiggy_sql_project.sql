-- Weiggy data analysis
drop table if exists swiggy;
create table swiggy
	(
		State varchar(100),
		City varchar(500),
		OrderDate date,	
		RestaurantName varchar(500),
		Location varchar(500),
		Category varchar(500),
		DishName varchar(200),
		Price float	,
		Rating	float,
		RatingCount int

	);


	select * from swiggy;


-- data validation and cleaning
-- null check

select 
	sum(case when state is null then 1 else 0 end ) as null_state,
	sum(case when city is null then 1 else 0 end ) as null_city,
	sum(case when orderdate is null then 1 else 0 end) as null_orderdate,
	sum(case when restaurantname is null then 1 else 0 end) as null_restaurantname,
	sum(case when location is null then 1 else 0 end ) as null_location,
	sum(case when category is null then 1 else 0 end ) as null_category,
	sum(case when dishname is null then 1 else 0 end ) as null_disnname,
	sum(case when price is null then 1 else 0 end ) as null_price,
	sum(case when rating is null then 1 else 0 end ) as null_rating,
	sum(case when ratingcount is null then 1 else 0 end ) as null_ratingcount

from swiggy;


-- blank or empty fiels

select * from swiggy
where state='' or city=''  or restaurantname='' or location='' or category='' or dishname='' 


--- duplicate data
select 
	state, city, restaurantname, location, category, dishname,price, rating, ratingcount, count(*) as cnt
from swiggy
	group by state, city, restaurantname, location, category, dishname,price, rating, ratingcount
	having count(*)>1

-- delete duplication
with cte  as 
	( 
		select *,
		row_number() over(partition by state, city, restaurantname, location, category, dishname,price, rating, ratingcount order by (select null))
	 as rn 
	 from swiggy
	
	)
	delete from cte where rn>1


select *,
	row_number() over( partition by state, city, restaurantname, location, category, dishname, price,
	rating, ratingcount order by (select null) desc)
	from swiggy


--- creating schma

-- dimension table
-- date table

create table dim_date(
	date_id serial primary key,
	full_date date,
	year int,
	month int,
	month_name varchar(50),
	quarter int,
	day int,
	week int
);

select * from swiggy


-- dim location
create table dim_location(
	location_id serial primary key ,
	state varchar(100),
	city varchar(100),
	location varchar(200)
	);

-- dim resturant
create table dim_resturant(
restaurant_id serial primary key,
restaurantname varchar(100)
);


-- dim category
drop table if exists dim_category;
create table dim_category(
category_id serial primary key,
category varchar(500)
);

-- dim dish
create table dim_dish(
dish_id  serial primary key,
dishname varchar(200)
);

-----------------------------------------------------------------
-- fact table
create table fact_swiggy_order(
order_id serial primary key,

date_id int,
price float,
rating float,
ratingcount int,

location_id int,
restaurant_id int,
category_id int,
dish_id int,

foreign key (date_id) references dim_date(date_id),
foreign key (location_id) references dim_location(location_id),
foreign key (restaurant_id) references dim_resturant(restaurant_id),
foreign key (category_id) references dim_category(category_id),
foreign key (dish_id) references dim_dish(dish_id )

);
-----------------------------------------------------------------
-- inset data into dim_state table from swiggy data
insert into dim_date(
    full_date,
    year,
    month,
    month_name,
    quarter,
    day,
    week
)

select distinct
    orderdate,
    extract(year from orderdate),
    extract(month from orderdate),
    to_char(orderdate, 'Month'),
    extract(quarter from orderdate),
    extract(day from orderdate),
    extract(week from orderdate)

from swiggy
where orderdate is not null;

select * from dim_date;

-----------------------------------------------------------
--- inset data into dim_location table

insert into dim_location(
state,
city,
location
)
select distinct  state, city, location
from swiggy


select * from dim_location;


-----------------------------------------------------------------


-- inset data into dim_category table form swiggy table
alter table dim_category
alter column category type varchar(200);

insert into dim_category( category)
select distinct category from swiggy;


select * from dim_category

------------------------------------------------------------------------
-- insert data into dim_dish table from swiggy table
select * from dim_dish;

insert into dim_dish(dishname)
select distinct dishname from swiggy;


--------------------------------------------------------------------------
-- insert data into dim_resturant table from swiggy table
select * from dim_resturant;

insert into dim_resturant(restaurantname)
select distinct restaurantname from swiggy;

--------------------------------------------------------------------------
-- insert data into fact table
select * from fact_swiggy_order;

insert into fact_swiggy_order (date_id, price, rating, ratingcount, location_id, restaurant_id, category_id, dish_id)
select dd.date_id,
	s.price,
	s.rating,
	s.ratingcount,

	dl.location_id,
	dr.restaurant_id,
	dc.category_id,
	dsh.dish_id
from swiggy s

join dim_date dd 
on 
dd.full_date=s.orderdate


select * from fact_swiggy_order

------------------------------------------------------------------------------
select* from fact_swiggy_order f
join dim_date d 
on
f.date_id=d.date_id

join dim_location l
on
f.location_id=l.location_id

join dim_resturant r
on 
f.restaurant_id=r.restaurant_id

join dim_category c
on
f.category_id=c.category_id

join dim_dish dsh
on
f.dish_id=dsh.dish_id


join dim_resturant dr 
on  
f.restaurant_id=dr.restaurant_id

join dim_category dc
on
f.category_id=dc.category_id

join dim_dish dis
on
f.dish_id=dis.dish_id;

-- completed data cleaning and processing
-------------------------------------------------------------------------------------------

-- now start 
-- KPI's 

-----------------------------------------------------------------------------------------
-- total orders
select count(*) as total_order
from fact_swiggy_order;


-- total revenuw in millions
select 
round(sum(price::numeric)/1000000,2)||'INR million' as total_revenue
from fact_swiggy_order;

-- avg dish parice
select round(avg(price)::numeric,2)||'INR' as avg_dish_price 
from fact_swiggy_order;


-- alternative way to calculate avg dish price
select 
	round(avg(price::numeric),2)|| 'INR'  as avg_dish_price 

from fact_swiggy_order;


-- avg rating
select 
round(avg(rating::numeric),0) as avg_rating
from fact_swiggy_order;

--Deep dive business analsys
-- monthly order trends
SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(*) AS total_orders
FROM fact_swiggy_order f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;

--- quarterly trends
select 
	d.year,
	d.quarter,
	count(*) as total_orders
from fact_swiggy_order f
join dim_date d
	on f.date_id=d.date_id
group by 
	d.year,
	d.quarter
order by 
	d.year,
	d.quarter;
------------------------------------------------------------------------
--- order by day of week
select 
	extract(dow from d.full_date) as day_name,
	count(*) as totl_orders
from fact_swiggy_order f
join dim_date d
on f.date_id=d.date_id
group by 1
order by 2;
---- or 
select 
	extract(dow from d.full_date) as day_number,
	to_char(d.full_date, 'day') as day_name,
	count(*) as total_orders
FROM fact_swiggy_order f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY 1, 2
ORDER BY 1;

------------------------------------------------------------------------

-- top 10 cities by volume
select 
	l.city,
	count(*) as total_volume
from fact_swiggy_order f

join dim_location l
on f.location_id=l.location_id
group by 1
order by 2 desc
limit 10

-- top 10 cities by price
select
	l.city,
	round(sum(price::numeric),0)||' INR' as total_price
from fact_swiggy_order f
join dim_location l
on 
f.location_id=l.location_id
group by 1
order by 2 desc
limit 10

-- revenue contributition by state
select 
	state,
	round(sum(price::numeric)/1000000,2)||' INR in million' as revenue_contributition_by_state
from fact_swiggy_order f
join dim_location l
on
f.location_id=l.location_id
group by 1
order by 2 desc
-----------------------------------------------------------------
-- top 10 resturant by orders

select 
	restaurantname,
	count(*) as total_number_of_order
from fact_swiggy_order f
join dim_resturant r
on
f.restaurant_id=r.restaurant_id
group by 1
order by 2 desc
limit 10

------------------------------------------------------------------
-- top categories by order volume
select 
dis.dishname,
count(*) as order_volume
from fact_swiggy_order f
join 
dim_dish dis
on
f.dish_id=dis.dish_id
group by 1
order by 2 desc
limit 10

---------------------------------------------------------------------
-- cusine performanece (order + ave rating)


select
	d.dishname,
	round(avg(f.rating::numeric),1) as avg_rating,
	count(*) as total_order
from fact_swiggy_order f
join
dim_dish d
on
f.dish_id=d.dish_id
group by 1
order by 3 desc

----------------------------------------------------------------------

-- total order by price range

select * from fact_swiggy_order

with cte as (
	select *,
		case
			when (price::numeric) <100 then '100 below'
			when (price::numeric) between 100 and 199 then '100 to 199'
			when (price::numeric) between 200 and 299 then '200 to 299'
			when (price::numeric) between 300 and 399 then '300 to 399'
			when (price::numeric) between 400 and 499 then '400 to 499'
			else '500 above'
		end as price_range
	from fact_swiggy_order 
	)
select 
	price_range,
	count(*) as total_order
from cte
group by 1
order by 2 desc