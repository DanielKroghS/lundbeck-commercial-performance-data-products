SELECT
    interaction_id,
    COUNT(*) AS number_of_records
FROM {{ ref('int_crm_interactions') }}
GROUP BY interaction_id
HAVING COUNT(*) > 1