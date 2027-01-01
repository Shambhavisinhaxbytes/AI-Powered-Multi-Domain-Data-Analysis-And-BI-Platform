SELECT
    t.name AS TableName,
    SUM(p.rows) AS TotalRows,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM sys.key_constraints k
            WHERE k.parent_object_id = t.object_id
            AND k.type = 'PK'
        )
        THEN 'Yes'
        ELSE 'No'
    END AS PrimaryKeyExists
FROM sys.tables t
JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE t.name IN (
    'customers',
    'products',
    'sales',
    'transactions',
    'vendors',
    'expenses'
)
AND p.index_id IN (0, 1)
GROUP BY t.name, t.object_id
ORDER BY t.name;