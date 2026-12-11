--creating table agents


CREATE TABLE agents(
  agentid INT IDENTITY(1,1) PRIMARY KEY,
  agentname VARCHAR(60) NOT NULL,
  supporttier VARCHAR(20) NOT NULL CHECK(supporttier IN('L1' , 'L2' , 'L3')),
  shift VARCHAR(40) NOT NULL CHECK(shift IN('morning' , 'afternoon' , 'night'))
  );

--creating table clients

CREATE TABLE clients(
  clientid INT IDENTITY(1,1) PRIMARY KEY,
  clientname VARCHAR(50) NOT NULL,
  slalimithours INT NOT NULL
  );

--creating table tickets


CREATE TABLE tickets(
  ticketid INT IDENTITY(9001,1) PRIMARY KEY,
  clientid INT FOREIGN KEY REFERENCES clients(clientid),
  agentid INT FOREIGN KEY REFERENCES agents(agentid),
  priority VARCHAR(50) NOT NULL CHECK (priority IN('critical','high' , 'medium' , 'low')),
  createdat DATETIME NOT NULL,
  resolvedat DATETIME NULL,
  status VARCHAR(40) NOT NULL CHECK(status IN('open' , 'in progress' ,'resolved'))
  );




-- creating non clustered index


CREATE INDEX IX_ticket_status_createdon ON tickets(status,createdat)




--inserting into agents

insert into agents(agentname , supporttier , shift)
values
  ('Sandhya Kandi', 'L2', 'Morning'),
  ('Rohan Deshmukh', 'L1', 'Morning'),
  ('Priya Nair', 'L2', 'Afternoon'),
  ('Arjun Reddy', 'L3', 'Night')



--inserting into clients

insert into clients(clientname , slalimithours)
values
  ('Airtel Enterprise', 4),
  ('HDFC FinServe', 8),
  ('Apollo Health', 24)



--insertting into tickets
insert into tickets(clientid,agentid,priority,createdat,resolvedat , status)
values 
  (1, 1, 'Critical', '2026-03-01 09:00:00', '2026-03-01 12:00:00', 'Resolved'),
  (1, 2, 'Critical', '2026-03-02 10:00:00', '2026-03-02 16:30:00', 'Resolved'),
  (2, 1, 'High', '2026-03-03 11:00:00', '2026-03-03 17:00:00', 'Resolved'),
  (2, 3, 'High', '2026-03-04 14:00:00', '2026-03-05 01:00:00', 'Resolved'),
  (3, 2, 'Medium', '2026-03-05 09:30:00', '2026-03-05 18:30:00', 'Resolved'),
  (1, 3, 'Critical', '2026-03-06 15:00:00', NULL, 'Open')




select t.TicketID, c.ClientName, a.AgentName,DATEDIFF(HOUR, t.CreatedAt, t.ResolvedAt) AS ResolutionHours,
case
  when DATEDIFF(HOUR, t.CreatedAt, t.ResolvedAt) <= c.SLALimitHours THEN 'Within SLA'
  else 'SLA Breached'
end AS slastatus
from agents a
inner join  tickets t on a.agentid = t.agentid
inner join clients c on c.clientid = t.clientid
where t.status ='resolved'



select c.clientname , count(t.ticketid) as resolvedtickets ,
SUM(CASE WHEN DATEDIFF(HOUR, t.CreatedAt, t.ResolvedAt) <= c.SLALimitHours THEN 1 ELSE 0 END) AS WithinSLACount,
SUM(CASE WHEN DATEDIFF(HOUR, t.CreatedAt, t.ResolvedAt) > c.SLALimitHours THEN 1 ELSE 0 END) AS BreachedCount
from clients c
inner join tickets t
on c.clientid = t.clientid
where t.status ='resolved'
group  by c.clientname 



select a.agentname , a.supporttier , a.shift
from agents a
left join tickets t
on a.agentid = t.agentid
where t.ticketid IS NULL


select 
CAST(CreatedAt AS DATE) AS TicketDate,
COUNT(TicketID) AS DailyTickets,
  SUM(COUNT(TicketID)) OVER (ORDER BY CAST(CreatedAt AS DATE)) AS CumulativeTickets
from tickets GROUP BY CAST(CreatedAt AS DATE)




GO
CREATE VIEW vw_TicketOperations
AS
  select t.ticketid , c.clientname , a.agentname , a.supporttier ,
t.priority , t.createdat , t.resolvedat , DATEDIFF(HOUR, t.CreatedAt, t.ResolvedAt) AS ResolutionHours,
t.status 
from agents a
inner join tickets t on a.agentid =t.agentid
inner join clients c on c.clientid = t.clientid 
GO


CREATE PROCEDURE sp_GetAgentPerformance
@SupportTier VARCHAR(20)

AS
BEGIN
select agentname , supporttier,
COUNT(TicketID) AS ResolvedTickets, 
AVG(ResolutionHours) AS AvgResolutionHours
from  vw_TicketOperations
where supportTier = @SupportTier and Status = 'Resolved'
group by agentname ,supporttier

END
GO

    








  
