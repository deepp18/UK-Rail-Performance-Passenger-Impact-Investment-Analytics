USE UkRailAnalytics;
GO
Select * from dbo.[3123]
Select     operator_name,
    COUNT(*) AS quarters_recorded,
    SUM(number_of_trains_planned) AS total_trains_planned,
    SUM(cancellations) AS total_cancellations,
    CAST(
        100.0 * SUM(cancellations)
        / NULLIF(SUM(number_of_trains_planned), 0)
        AS DECIMAL(10, 2)
    ) AS cancellation_rate from dbo.[3123] group by operator_name order by cancellation_rate desc


SELECT
    operator_name,
    SUM(cancellations_due_to_infrastructure_and_network_management)
        AS infrastructure_network_management,
    SUM(cancellations_due_to_infrastructure_owner_external_event)
        AS infrastructure_external_events,
    SUM(cancellations_due_to_train_operator_fault)
        AS operator_fault,
    SUM(cancellations_due_to_operator_external_event)
        AS operator_external_events,
    SUM(cancellations) AS total_cancellations
FROM dbo.[3123]
GROUP BY operator_name
ORDER BY total_cancellations DESC;


    SELECT
      
     100*   SUM(cancellations_due_to_infrastructure_and_network_management)/ SUM(cancellations)
            AS infrastructure_network_management,
     100*    SUM(cancellations_due_to_infrastructure_owner_external_event)/ SUM(cancellations)
            AS infrastructure_external_events,
     100*    SUM(cancellations_due_to_train_operator_fault)/ SUM(cancellations)
            AS operator_fault,
      100*   SUM(cancellations_due_to_operator_external_event)/ SUM(cancellations)
            AS operator_external_events
    FROM dbo.[3123];


    
    WITH Quarterly AS (
        SELECT
            operator_name,
            period_start,
            period_end,
            quarterly_cancellations_percentage,
            LAG(quarterly_cancellations_percentage) OVER (
                PARTITION BY operator_name
                ORDER BY period_start
            ) AS previous_quarter_rate
        FROM dbo.[3123]
    )
    SELECT
        operator_name,
        period_start,
        period_end,
        previous_quarter_rate,
        quarterly_cancellations_percentage AS current_quarter_rate,
        quarterly_cancellations_percentage - previous_quarter_rate
            AS change_percentage_points
    FROM Quarterly
    WHERE previous_quarter_rate IS NOT NULL
    ORDER BY change_percentage_points DESC;


