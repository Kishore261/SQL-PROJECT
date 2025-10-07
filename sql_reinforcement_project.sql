show databases;

use imdb;
show tables;
-- total number of records in each table of database

select table_name,table_rows from information_schema.tables
where table_schema = 'imdb';

-- identify which column  in movie table contains null
describe movie;
select
   count(*) as total_rows,
      sum(case when id is null then 1 else 0 end) as id_null,
	  sum(case when title is null then 1 else 0 end) as title_null,
	  sum(case when year is null then 1 else 0 end) as year_null,
      sum(case when date_published is null then 1 else 0 end) as date_published_null,
	  sum(case when duration is null then 1 else 0 end) as duration_null,
      sum(case when country is null then 1 else 0 end) as country_null,
      sum(case when worlwide_gross_income  is null then 1 else 0 end) as worldwide_gross_income_null,
      sum(case when languages is null then 1 else 0 end) as languages_null,
      sum(case when production_company is null then 1 else 0 end) as production_company_null
	from movie;
    
    -- total no.of movie released in each yearand analyze how trend change in month wise
    
    select 
       YEAR(date_published) as release_year,
       MONTH(date_published)as release_month,
       count(*) as total_movies
       from movie
       where date_published is not null
       group by release_year,release_month
       order by release_year, release_month;
       
-- no of movies either us or india in year 2019
select count(*) as total_movies
from movie
where year = 2019 and country in( 'usa','india');

-- unique genre 
select distinct genre
from genre;
-- count how many movies exclusive  to one genre 
select count(*) as single_genre_movie
from genre
where genre not like "%,%";

-- genre has highest no of movies produced 
select genre , count(*) as movie_count
from genre
group by genre
order by movie_count desc
limit 1;

-- calculate average movie duration for each genre
describe genre;
select g.genre , AVG(m.duration) as average_duration
from movie m
join genre g on m.id=g.movie_id
group by g.genre
order by average_duration desc;
       
-- identify actors and actress who appeared more than 3 movies with rating below 5
describe ratings;
select n.name, count(rm.movie_id) as movie_count,
avg(rt.avg_rating) as avg_rating
from names n 
join role_mapping rm on n.id=rm.name_id
join ratings rt on rm.movie_id=rt.movie_id
group by n.id,n.name
having count(rm.movie_id)>3 and avg(rt.avg_rating)<5;

-- minimum and maximum values for each column in rating excluding  movie_id column
describe ratings;
select 
min(avg_rating) as minimum_rating,
max(avg_rating) as maximum_rating,
min(total_votes) as minimum_votes,
max(total_votes) as maximum_votes,
min(median_rating) as min_median_rating,
max(median_rating) as max_median_rating
from ratings;

-- top most 10 movies based on ratings
describe movie;
select m.title , r.avg_rating as rating
from movie m
join ratings r on m.id= r.movie_id
order by r.avg_rating desc
limit 10;

-- summarize rating table group by movie based on median ratings
describe ratings;

select m.title,
case when r.avg_rating <2.5 then 'low'
when r.avg_rating>=2.5 and r.avg_rating<7.5 then 'median'
else 'High'
end as rating_range,
count(*) as num_ratings,
avg(r.avg_rating) as avg_rating
from movie m
join ratings r on m.id=r.movie_id
group by m.id,m.title,rating_range
order by m.title, rating_range

-- movies in usa march 2017 and specific genre and had +1000 votes
select count(*) as num_movies
from movie m
join genre g on m.id=g.movie_id
join ratings r on r.movie_id=m.id
where m.country ='USA' and year (m.date_published) = 2017 and  month(m.date_published)=3 and
g.genre ='action' and r.total_votes > 1000;

-- movie  from each genre  begin with THE and greater avg rating than 8
select g.genre,m.title,r.avg_rating from movie m 
join ratings r on m.id=r.movie_id
join genre g on g.movie_id=m.id
where m.title like  'The%' and r.avg_rating > 8;

-- movie release in april 1 (2018- 2019) and median ratings =8
select count(*) as movie_count
from movie m
join ratings r on m.id= r.movie_id
where m.date_published between '2018.04.01' and '2019.04.01' and r.median_rating = 8 ;

-- german movie receive more votes on avg than italian movies
describe ratings;
select country, avg(r.total_votes)as avg_votes from movie m 
join ratings r on r.movie_id = m.id 
where country in ('GERMANY','ITALY')
group by country;

-- name table column has null value
describe names;
select count(*) as total_rows,
sum(case when id is null then 1 else 0 end) as id_null,
sum(case when name is null then 1 else 0 end) as name_null,
sum(case when height is null then  1 else 0 end) as height_null,
sum(case when date_of_birth is null then 1 else 0 end) as date_of_birth_null,
sum(case when known_for_movies is null then 1 else 0 end) as known_for_movies_null
from names;

-- top 2 actors have median rating of 8 and more
describe ratings;
select  n.name,count(*) as movie_count
from role_mapping rm
join names n on rm.name_id= n.id
join ratings r on rm.movie_id=r.movie_id
where rm.category ='actor' and r.median_rating >=8
group by n.name 
order by movie_count desc
limit 2;

-- Top Three production company  based on total no of votes 

select m.production_company , sum(r.total_votes) as total_votes
from movie m 
join ratings r on r.movie_id=m.id
group by m.production_company
order by total_votes desc
limit 3;

-- directors worked more than 3 movies 
describe director_mapping;
select n.name as directors_name,
count(d.movie_id)as movie_count
from director_mapping d 
join names n on d.name_id = n.id
group by d.name_id, n.id
having count(d.movie_id)> 3
order by movie_count desc;

-- Avg height of actors and actress 
select r.category, avg(n.height) as avg_height 
from role_mapping r
join names n  on r.name_id=n.id
where r.category in ('actor' ,'actress')
group by r.category;


-- 10 oldest movies with title, director name,released year,country
describe director_mapping;
select m.title, n.name as director_name,year(m.date_published) as released_year,m.country from movie m
join director_mapping d on d.movie_id = m.id
join names n on n.id= d.name_id
order by  released_year asc
limit 10;

-- top 5 movies with higest votes and genre
select m.title , sum(r.total_votes) as total_votes,group_concat(g.genre) as genre
from movie m 
join ratings r on r.movie_id= m.id
join genre g on g.movie_id=m.id
 group by m.title ,m.id
 order by total_votes desc
 limit 5;
 
-- movie with longer duration with genre and production company
select m.title, m.duration, m.production_company, group_concat(g.genre) as genre
from movie m
join genre g on g.movie_id=m.id
where m.duration = (SELECT max(duration)from movie)
group by m.id, m.title, m.duration,m.production_company;


-- TOTAL NUMBER OF VOTES IN 2018 MOVIE RELEASED
select m.title, sum(r.total_votes) as total_votes from movie m
join ratings r on r.movie_id = m.id
where year(m.date_published)='2018'
group by m.id,m.title
order by total_votes desc;

-- most common movie language 
select languages,count(*) as movie_count from movie 
group by languages
order by movie_count desc
limit 1 ;