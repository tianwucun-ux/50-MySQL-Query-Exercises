drop database if exists mysql_test ;
create database mysql_test;
use mysql_test;

create table student(
                        s_id int,
                        s_name varchar(8),
                        s_birth date,
                        s_sex varchar(4)
);

insert into student values
                        (1,'赵雷','1990-01-01','男'),
                        (2,'钱电','1990-12-21','男'),
                        (3,'孙风','1990-05-20','男'),
                        (4,'李云','1990-08-06','男'),
                        (5,'周梅','1991-12-01','女'),
                        (6,'吴兰','1992-03-01','女'),
                        (7,'郑竹','1989-07-01','女'),
                        (8,'王菊','1990-01-20','女');

create table course(
                       c_id int,
                       c_name varchar(8),
                       t_id int
);

insert into course values
                       (1,'语文',2),
                       (2,'数学',1),
                       (3,'英语',3);

create table teacher(
                        t_id int,
                        t_name varchar(8)
);

insert into teacher values
                        (1,'张三'),
                        (2,'李四'),
                        (3,'王五');

create table score (
                       s_id int,
                       c_id int,
                       s_score int
);

insert into score values
                      (1,1,80),
                      (1,2,90),
                      (1,3,99),
                      (2,1,70),
                      (2,2,60),
                      (2,3,65),
                      (3,1,80),
                      (3,2,80),
                      (3,3,80),
                      (4,1,50),
                      (4,2,30),
                      (4,3,40),
                      (5,1,76),
                      (5,2,87),
                      (6,1,31),
                      (6,3,34),
                      (7,2,89),
                      (7,3,98);

# 1、查询“01”课程比“02”课程成绩高的学生的信息及课程分数。
select s.*,sc1.s_score,sc2.s_score
from student s
         inner join (select * from score where c_id=1) sc1 on s.s_id=sc1.s_id
         inner join (select * from score where c_id=2) sc2 on s.s_id=sc2.s_id
where sc1.s_score>sc2.s_score;

# 2、查询“01”课程比“02”课程成绩低的学生的信息及课程分数。
select s.*,sc1.s_score,sc2.s_score
from student s
         inner join (select * from score where c_id=1) sc1 on s.s_id=sc1.s_id
         inner join (select * from score where c_id=2) sc2 on s.s_id=sc2.s_id
where sc1.s_score<sc2.s_score;
# 3、查询平均成绩大于等于60分的同学的学生编号、学生姓名和平均成绩。
select s.s_id,s.s_name,scoreTable.`avg(s_score)`
from student s
         inner join (select s_id,avg(s_score)
                     from score sc
                     group by s_id
)as scoreTable on s.s_id=scoreTable.s_id
where scoreTable.`avg(s_score)`>=60;
# 4、查询平均成绩小于60分的同学的学生编号、学生姓名和平均成绩（包括有成绩的和无成绩的）。
select s.s_id,s.s_name,avg_score.`avg(s_score)`
from student s
         inner join (select s_id,avg(s_score)
                     from score sc
                     group by s_id
)as avg_score
                    on s.s_id=avg_score.s_id
where avg_score.`avg(s_score)`<60 or avg_score.`avg(s_score)` is null;

# 5、查询所有同学的学生编号、学生姓名、选课总数、所有课程的总成绩（没成绩的显示为 null）。

select s.s_id,s.s_name,sum_c_id.`sum(s_score)`,sum_c_id.`count(c_id)`
from student s
         left join (select s_id,count(c_id),sum(s_score)
                    from score
                    group by s_id) as sum_c_id
                   on s.s_id=sum_c_id.s_id;

# 6、查询「李」姓老师的数量。

select count(t_name)
from teacher
where t_name like '李%';

# 7、查询学过「张三」老师授课的同学的信息。

SELECT DISTINCT s.*
FROM student s
         INNER JOIN score sc ON s.s_id = sc.s_id
         INNER JOIN course c ON sc.c_id = c.c_id
         INNER JOIN teacher t ON c.t_id = t.t_id
WHERE t.t_name = '张三';

# 8、查询没学过“张三”老师授课的同学的信息。

select s.*
from student s
where s_id not in (
    select distinct sc.s_id
    from score sc
             join (
        select c.c_id
        from course c
                 join teacher t on c.c_id = t.t_id
        where t.t_name = '张三'
    ) t1
                  on t1.c_id = sc.c_id
);

# 9、查询学过编号为“01”并且也学过编号为“02”的课程的同学的信息。

select s.*
from student s
where s_id in (
    select s_id
    from score sc
    where c_id in (1,2)
    group by s_id
    having count(*) = 2
);

# 10、查询学过编号为“01”但是没有学过编号为“02”的课程的同学的信息。

select s.*
from student s
where s_id in    (
    select s_id
    from score sc
    where c_id = 1
      and s_id not in
          (select s_id
           from score sc
           where c_id = 2)
);

# 11、查询没有学全所有课程的同学的信息。
select *
from student s
where s_id not in (select s_id
                   from score sc
                   group by s_id
                   having count(*) = (select count(*) from course));
# 12、查询至少有一门课与学号为“01”的同学所学相同的同学的信息。

select s.*
from student s
         join (select distinct s_id
               from score sc
               where c_id in (select c_id
                              from score sc
                              where s_id = 1)) t1
              on t1.s_id = s.s_id;

# 13、查询和“01”号同学学习的课程完全相同的其他同学的信息。

select s.*
from student s
         join (select s_id
               from score sc
               where s_id != 1
               group by s_id
               having count(*) = (select count(*)
                                  from score sc
                                  where s_id = 1)) t1
              on s.s_id = t1.s_id;

# 14、查询没学过“张三”老师讲授的任一门课程的学生姓名。

select s_name
from student s
where s_id not in (select distinct s_id
                   from score sc
                            join (select c_id
                                  from teacher t
                                           join course c
                                                on t.t_id = c.t_id
                                  where t.t_name = '张三'
                   ) t1
                                 on t1.c_id = sc.c_id
);

# 15、查询两门及其以上不及格课程的同学的学号、姓名及其平均成绩。

select s.s_id,s.s_name,round(avg(sc.s_score),2) as avg_score
from student s
         join score sc
              on s.s_id = sc.s_id
where s.s_id in (select s_id
                 from score sc
                 where s_score < 60
                 group by s_id
                 having count(*) >= 2)
group by s_id,s_name;

# 16、检索“01”课程分数小于60，按分数降序排列的学生信息。

select s.*, s_score as sc01
from student s
         join (select s_id,s_score
               from score sc
               where c_id = 1
                 and s_score < 60) t1
              on t1.s_id = s.s_id
order by sc01 desc ;

# 17、按平均成绩从高到低显示所有学生的所有课程的成绩以及平均成绩。

select s.s_id as 学号, s.s_name as 姓名,
       sum(case c_id when 1 then s_score else 0 end) as 语文,
       sum(case c_id when 2 then s_score else 0 end) as 数学,
       sum(case c_id when 3 then s_score else 0 end) as 英语,
       ifnull(round(avg(s_score),2),0) as 平均成绩
from student s
         left join score sc
                   on s.s_id = sc.s_id
group by s.s_id , s.s_name
order by 平均成绩 desc ;

# 18、查询各科成绩最高分、最低分和平均分，以如下形式显示：课程ID、课程name、最高分、最低分、平均分、及格率、中等率、优良率、优秀率（及格为>=60，中等为70-80，优良为80-90，优秀为>=90）。

select c.c_id as 课程ID,
       c.c_name as 课程name,
       max(sc.s_score) as 最高分,
       min(sc.s_score) as 最低分,
       round(avg(sc.s_score),2) as 平均分,
       concat(round(sum(case when sc.s_score >= 60 then 1 else 0 end) / count(*) * 100,2),'%') as 及格率,
       concat(round(sum(case when sc.s_score between 70 and 80 then 1 else 0 end) / count(*) * 100,2),'%') as 中等率,
       concat(round(sum(case when sc.s_score between 80 and 90 then 1 else 0 end) / count(*) * 100,2),'%') as 优良率,
       concat(round(sum(case when sc.s_score >= 90 then 1 else 0 end) / count(*) * 100,2),'%') as 优秀率
from score sc
         join course c
              on c.c_id = sc.c_id
group by c.c_id,c.c_name;

# 19、按各科成绩进行排序，并显示排名。

select
    row_number() over (partition by c.c_id order by s_score desc ) as 排名,
    c.c_id ,
    c.c_name ,
    sc.s_score ,
    s.s_id ,
    s.s_name
from score sc
         join course c on c.c_id = sc.c_id
         join student s on s.s_id = sc.s_id;

# 20、查询学生的总成绩并进行排名。

select row_number() over (order by sum_score desc ) as 排名,
       t1.*,
       s.s_name
from student s
         join (select s_id , sum(s_score) as sum_score
               from score sc
               group by s_id) t1
              on s.s_id = t1.s_id;

# 21、查询不同老师所教不同课程平均分从高到低显示。

select distinct t.*,
                c.c_id,
                c.c_name,
                round(avg(sc.s_score), 2) as avg_score
from score sc
         join course c on c.c_id = sc.c_id
         join teacher t on t.t_id = c.t_id
group by t.t_id, c.c_id, t.t_name , c.c_name
order by avg_score desc;

# 22、查询所有课程的成绩第2名到第3名的学生信息及该课程成绩。

with ranked as (
    select c.c_name,
           s.*,
           sc.s_score,
           row_number() over (partition by c.c_name
               order by sc.s_score desc ) as rank_no
    from score sc
             join course c on c.c_id = sc.c_id
             join student s on s.s_id = sc.s_id
)
select *
from ranked
where rank_no in (2,3)
order by ranked.c_name;

# 23、统计各科成绩各分数段人数：课程编号、课程名称、[100-85]、[85-70]、[70-60]、[0-60]及所占百分比。

select c.c_id,
       c.c_name,
       sum(case when sc.s_score between 85 and 100 then 1 else 0 end) as '[100-85]',
       concat(round(sum(case when sc.s_score between 85 and 100 then 1 else 0 end)/count(*)*100,2),'%') as 百分比,
       sum(case when sc.s_score between 70 and 85 then 1 else 0 end) as '[85-70]',
       concat(round(sum(case when sc.s_score between 70 and 85 then 1 else 0 end)/count(*)*100,2),'%') as 百分比,
       sum(case when sc.s_score between 60 and 70 then 1 else 0 end) as '[70-60]',
       concat(round(sum(case when sc.s_score between 60 and 70 then 1 else 0 end)/count(*)*100,2),'%') as 百分比,
       sum(case when sc.s_score between 0 and 60 then 1 else 0 end) as '[70-60]',
       concat(round(sum(case when sc.s_score between 0 and 60 then 1 else 0 end)/count(*)*100,2),'%') as 百分比
from score sc
         join course c on c.c_id = sc.c_id
group by c.c_id , c.c_name;

# 24、查询1990年出生的学生名单。

select s_id, s_name, s_birth, s_sex
from student s
where year(s_birth) = 1990;

# 25、查询各科成绩前三名的记录。

with rk as (
    select s.*,
           c.c_name,
           c.c_id,
           sc.s_score,
           row_number() over (partition by c.c_id order by sc.s_score desc) as ranked
    from score sc
             join course c on c.c_id = sc.c_id
             join student s on s.s_id = sc.s_id
)
select *
from rk
where ranked in (1,2,3);

# 26、查询每门课程被选修的学生数。

select c.c_id,
       c.c_name,
       count(s.s_id)
from score sc
         join student s on s.s_id = sc.s_id
         join course c on c.c_id = sc.c_id
group by c.c_id,c.c_name;

# 27、查询任何一门课程成绩在70分以上的姓名、课程名称和分数。

select s.s_id ,
       s.s_name ,
       c.c_name,
       sc.s_score
from score sc
         join student s on s.s_id = sc.s_id
         join course c on c.c_id = sc.c_id
where sc.s_score > 70;

# 28、查询不及格的课程。

select c.c_name
from score sc
         join course c on c.c_id = sc.c_id
where sc.s_score < 60
group by c_name;

# 29、查询课程编号为01且课程成绩在80分以上的学生的学号和姓名。

select s.s_id,
       s.s_name
from score sc
         join student s on s.s_id = sc.s_id
where sc.c_id = 1 and sc.s_score >= 80;

# 30、求每门课程的学生人数。

select sc.c_id,
       count(*)
from score sc
group by sc.c_id;

# 31、成绩不重复时，查询选修「张三」老师所授课程的学生中，成绩最高的学生信息及其成绩。

with best_student as (
    select sc.s_id,
           sc.s_score,
           row_number() over (order by sc.s_score desc ) as score_rank
    from score sc
             join course c on c.c_id = sc.c_id
             join teacher t on t.t_id = c.t_id
    where t.t_name = '张三'
)
select s.*,
       best_student.s_score
from student s
         join best_student on s.s_id = best_student.s_id
where score_rank = 1;

# 32、查询每门课程的平均成绩，结果按平均成绩降序排列，平均成绩相同时，按课程编号升序排列。

select t1.*
from (select sc.c_id,
             c.c_name,
             round(avg(sc.s_score) , 2) as avg_score
      from score sc
               join course c on c.c_id = sc.c_id
      group by sc.c_id , c.c_name) t1
order by t1.avg_score desc , t1.c_id;

# 33、查询平均成绩大于等于85的所有学生的学号、姓名和平均成绩。

select s.s_id,
       s.s_name,
       round(avg(sc.s_score),2) as avg_score
from score sc
         join student s on s.s_id = sc.s_id
group by s.s_id, s.s_name
having avg_score >= 85;

# 34、查询课程名称为“数学”，且分数低于60的学生姓名和分数。

select s.s_name,
       math.c_name,
       math.s_score
from student s
         join (select distinct c.c_id,
                               c.c_name,
                               sc.s_id,
                               sc.s_score
               from score sc
                        join course c on c.c_id = sc.c_id
               where c_name = '数学') math
              on math.s_id = s.s_id
where math.s_score < 60;

# 35、查询所有学生的课程及分数情况。

select distinct s.s_id,
                s.s_name,
                sum(case when c.c_id = 1 then sc.s_score else 0 end) as '语文',
                sum(case when c.c_id = 2 then sc.s_score else 0 end) as '数学',
                sum(case when c.c_id = 3 then sc.s_score else 0 end) as '英语'
from score sc
         join student s on s.s_id = sc.s_id
         join course c on c.c_id = sc.c_id
group by s.s_id , s.s_name;

# 36、查询每门课程成绩最好的前两名。

select t1.c_id,
       s.s_name,
       t1.s_score,
       t1.score_rank
from student s
         join (select sc.c_id,
                      sc.s_id,
                      sc.s_score,
                      row_number() over (partition by sc.c_id order by sc.s_score desc ) as score_rank
               from score sc) t1
              on s.s_id = t1.s_id
where t1.score_rank in (1,2)
order by t1.c_id , t1.score_rank;

# 37、统计每门课程的学生选修人数（超过5人的课程才统计）。

select c.c_id,
       c.c_name,
       count(sc.s_id) as count_s
from score sc
         join course c on c.c_id = sc.c_id
group by c.c_id , c.c_name
having count_s >= 5;

# 38、检索至少选修两门课程的学生学号。

select s.s_id,
       s.s_name,
       count(c_id) as count_c
from score sc
         join student s on s.s_id = sc.s_id
group by s.s_id , s.s_name
having count_c >= 2;

# 39、查询选修了全部课程的学生信息。

select s.s_id,
       s.s_name,
       count(c_id) as count_c
from score sc
         join student s on s.s_id = sc.s_id
group by s.s_id , s.s_name
having count_c = (select count(*) from course);

# 40、查询选修“张三”老师所授课程的学生中，成绩最高的学生信息及其成绩。

select s.*,
       t1.s_score
from student s
         join (select sc.s_id,
                      sc.s_score,
                      row_number() over (order by sc.s_score desc) as best_score
               from score sc
                        join course c on c.c_id = sc.c_id
                        join teacher t on c.t_id = t.t_id
               where t.t_name = '张三') t1
              on s.s_id = t1.s_id
where t1.best_score = 1;

# 41、查询不同课程成绩相同的学生的学生编号、课程编号、学生成绩。

select sc.s_id,
       s.s_name,
       c.c_id,
       c.c_name,
       sc.s_score
from score sc
         join course c on c.c_id = sc.c_id
         join student s on s.s_id = sc.s_id
where sc.s_score in (select sc.s_score
                     from score sc
                     group by sc.s_score
                     having count(distinct sc.c_id) > 1);

# 42、查询每门课程成绩最好的前三名。

select t1.c_id,
       s.s_name,
       t1.s_score,
       t1.score_rank
from student s
         join (select sc.c_id,
                      sc.s_id,
                      sc.s_score,
                      row_number() over (partition by sc.c_id order by sc.s_score desc ) as score_rank
               from score sc) t1
              on s.s_id = t1.s_id
where t1.score_rank in (1,2,3)
order by t1.c_id , t1.score_rank;

# 43、统计每门课程的学生选修人数（超过5人的课程才统计），要求输出课程号和选修人数，查询结果按人数降序排列，若人数相同，按课程号升序排列。



# 44、查询各学生的年龄（只按年份计算）。

# 45、按出生日期计算年龄（当前月日 < 出生月日则年龄减一）。

# 46、查询本周过生日的学生。

# 47、查询下周过生日的学生。

# 48、查询本月过生日的学生。

# 49、查询下月过生日的学生。

# 50、查询下月过生日的学生（与第49题对应，不同版本编号略有差异，均属生日类查询）。