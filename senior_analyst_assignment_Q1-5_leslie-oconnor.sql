/*** Understood.org
 Senior Analyst Analytics Assignment
 Leslie O'Connor
 Analytics Presentation: https://www.beautiful.ai/player/-OdE6O3gFkFp5G52j4IQ
***/

/****************** QUESTION 1 *******************/ 

	#1 Avg session duration per user

	with eng_per_user as (
		select
		understood_id,
		avg(session_engagement_second) avg_engagement_second
		from session 
		group by 1
	)

	select
		avg(avg_engagement_second/60) avg_engagement_min
		from eng_per_user

	#result: overall avg session duration per user is 1.1 mins


/****************** QUESTION 2 *******************/ 


	#2 Avg pageviews per user

	with pv_per_user as ( 
	select
	understood_id,
	count(unique_pageview_id) pv_count
	from pageview
	group by 1
	)

	select
	avg(pv_count) avg_pv
	from pv_per_user

	#result: overall avg pageviews per user is 1.7 views.


/****************** QUESTION 3.a *******************/ 

	#3 Device

	with pv_per_user as ( 
	select
	understood_id,
	case
	  when p.device_class not in ('Tablet','Desktop','Phone') then 'Others'
	  else p.device_class
	end as device_class,
	count(unique_pageview_id) pv_count
	from `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` p
	group by 1,2
	),


	eng_per_user as (
		select
		s.understood_id,
		case
		  when p.device_class not in ('Tablet','Desktop','Phone') then 'Others'
		  else p.device_class
		end as device_class,
		avg(session_engagement_second) avg_engagement_second
		from `leafy-tuner-472317-d3.senior_analyst_case_study.session` s
	  join `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` p
	  on s.understood_id=p.understood_id
		group by 1,2
	)

	select
	pv.device_class,
	sum(pv.pv_count) sum_tot,
	round(avg(pv_count),2) avg_pv,
	round(avg(avg_engagement_second/60),2) avg_engagement_min
	from pv_per_user pv
	join eng_per_user eng
	on pv.device_class=eng.device_class
	group by 1
	order by sum_tot desc

	/* Output
	Row	device_class	sum_tot	avg_pv	avg_engagement_min
	1	Desktop	1055836452	1.8	1.07
	2	Phone	931245770	1.53	1.11
	3	Tablet	481036	1.93	1.52
	4	Others	87210	1.07	0.06
	*/

	#result: Comparing Desktop and Phone because they make up the largest share of devices
	#Desktop has the most pageviews, higher avg pageviews per user (1.8) but slightly lower avg session duration per user (1.07)
	#Phone has 1.53 avg pageviews per user and slightly higher avg session duration per user (1.1)
	#analysis: phone users may view slightly fewer pages but they spend longer viewing them than Desktop
	#question: why would that be? is mobile-friendly mode less distractions? is this a good thing or bad thing? 
	#question: if people are viewing less, is it harder to read and they're spending longer? or are they more focused?

/****************** QUESTION 3.b *******************/ 

	#3 Channel

	with pv_per_user as ( 
	select
	p.understood_id,
	s.channel_category,
	count(unique_pageview_id) pv_count
	from `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` p
	join `leafy-tuner-472317-d3.senior_analyst_case_study.session` s
	on p.understood_id=s.understood_id
	group by 1,2
	),


	eng_per_user as (
		select
		s.understood_id,
		s.channel_category,
		avg(session_engagement_second) avg_engagement_second
		from `leafy-tuner-472317-d3.senior_analyst_case_study.session` s
		group by 1,2
	)

	select
	pv.channel_category,
	sum(pv.pv_count) sum_tot,
	round(avg(pv_count),2) avg_pv,
	round(avg(avg_engagement_second/60),2) avg_engagement_min
	from pv_per_user pv
	join eng_per_user eng
	on pv.channel_category=eng.channel_category
	group by 1
	order by sum_tot desc

	/* Output
	Row	channel_category	sum_tot	avg_pv	avg_engagement_min
	1	Organic Search	2038448440	1.59	1.1
	2	direct/other-unknown	255613844	1.92	1.07
	3	Paid Marketing	3272755	1.71	0.88
	4	Email	964320	2.79	1.4
	5	Organic Marketing	250035	1.6	1.02
	6	Organic Referral	4312	2.23	0.75
	*/

	#result: Organic Search results in the most pageviews (89%), followed by direct (11%), the remaining are <1%
	#Email has the highest avg pv per user (2.79) and the highest avg session duration (1.4), very engaged
	#Organic Search has the second highest avg session duration (1.1)
	#Shows that people who intentionally want to view the content will stay longer
	#Organic Search has the lowest avg pv per user showing that people are not viewing other pages and leave quickly
	#Direct has an average level of engagement & duration
	#How can we get people who visit via organic search to be more engaged?
	#Further Analysis: What is the source of returning visits? What is the source of the top 5 articles by session type?

/****************** QUESTION 4 *******************/ 

	#4 Top 5 Articles & Non-Bounces

	#Top 5 Most Visited articles by Pageviews
		select
		s.page_path_slug_initial,
		count(p.unique_pageview_id) total_pv
		from pageview p
		join session s
		on p.session_id = s.session_id
		where s.page_path_slug_initial is not null
		group by 1
		order by 2 desc
		limit 5

		/* Output:
		Row	page_path_slug_initial	total_pv
		1	conditions-covered-under-idea	1718
		2	what-is-dyslexia	1057
		3	what-is-a-504-plan	970
		4	the-difference-between-ieps-and-504-plans	963
		5	what-is-executive-function	868
		*/


	#Top 5 Where Users Did Not Bounce (more engaged users)
		select
		s.page_path_slug_initial,
		count(p.unique_pageview_id) total_pv
		from pageview p
		join session s
		on p.session_id = s.session_id
		where s.page_path_slug_initial is not null
		and s.engagement_is_bounce_session is false
		group by 1
		order by 2 desc
		limit 5

		/* Output:
		Row	page_path_slug_initial	total_pv
		1	conditions-covered-under-idea	1096
		2	what-is-a-504-plan	699
		3	what-is-dyslexia	691
		4	what-is-executive-function	632
		5	the-difference-between-ieps-and-504-plans	630
		*/

/****************** QUESTION 5 *******************/ 

	#5 Top 5 Articles v Overall - Pct share return sessions & avg scroll depth

	#For readability, using a Union on the Top 5 v All queries

	#top 5 articles queries
	with top_5_pvs as (
	  select
	  s.page_path_slug_initial,
	  p.site_section,
	  count(p.unique_pageview_id) pv_count
	  from `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` p
	  join `leafy-tuner-472317-d3.senior_analyst_case_study.session` s
	  on p.session_id = s.session_id
	  where site_section != '404' #cleanup
	  and page_path_slug_initial is not null #cleanup
	  group by 1,2
	  order by pv_count desc
	  limit 5
	),

	top_session_type as (
	  select 
	  s.session_id,
	  case when s.is_user_initial_session=true then 'new' else 'return' end as is_user_initial_session,
	  p.engagement_y_percentage_scrolled
	  from `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` p
	  join `leafy-tuner-472317-d3.senior_analyst_case_study.session` s
	  on s.session_id = p.session_id
	  join top_5_pvs t
	  on s.page_path_slug_initial = t.page_path_slug_initial 
	),

	top_scroll_session_type as (
	  select
	  is_user_initial_session,
	  count(distinct session_id) as session_count,
	  avg(engagement_y_percentage_scrolled) as avg_scroll
	  from top_session_type
	  group by 1
	),

	top_total_sessions as (
	  select
	  sum(session_count) total_session_count
	  from top_scroll_session_type
	),

	#all articles queries
	all_session_type as (
	  select
	  case when session.is_user_initial_session=true then 'new' else 'return' end as is_user_initial_session,
	  count(distinct session.session_id) session_count,
	  avg(engagement_y_percentage_scrolled) avg_scroll
	  from `leafy-tuner-472317-d3.senior_analyst_case_study.session` session
	  join `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` pageview
	  on session.session_id=pageview.session_id
	  where pageview.site_section = 'articles'
	  group by 1
	),

	all_total_sessions as (
	  select
	  count(distinct session.session_id) total_session_count
	  from `leafy-tuner-472317-d3.senior_analyst_case_study.session` session
	  join `leafy-tuner-472317-d3.senior_analyst_case_study.pageview` pageview
	  on session.session_id=pageview.session_id
	  where pageview.site_section = 'articles'
	)

	select
	  'Top 5' as source,
	  sst.is_user_initial_session,
	  sst.session_count,
	  ts.total_session_count,
	  round(sst.avg_scroll,1) avg_scroll,
	  round((sst.session_count*100/ts.total_session_count),1) pct_share
	  from top_scroll_session_type sst
	  cross join top_total_sessions ts

	  UNION ALL

	select
		'All Articles' as source,
		all_st.is_user_initial_session,
		all_st.session_count,
		all_ts.total_session_count,
		round(all_st.avg_scroll,1) avg_scroll,
		round((session_count*100/total_session_count),1) pct_share
		from all_session_type all_st
		cross join all_total_sessions all_ts

	/* Output:
	Row	source	is_user_initial_session	session_count	total_session_count	avg_scroll	pct_share
	1	Top 5	new	1880	2820	39.3	66.7
	2	Top 5	return	940	2820	31.9	33.3
	3	All Articles	return	14171	47342	35.2	29.9
	4	All Articles	new	33171	47342	43.6	70.1
	*/

	#result: The Top 5 articles had a higher share of Return sessions (33%) than all (30%)
	#result: All articles had a higher avg scroll depth (41.1%) v (36.9%); New user sessions have more for both cohorts
	#note: to simplify, comment out the "is_user_initial_session" lines to compare without the session_type segment		

