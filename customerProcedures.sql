
USE cobalt;

-- Procedure 1
DELIMITER //

CREATE PROCEDURE sp_filter_GMO_by_commodity_type (
    IN p_commodity VARCHAR(100),
    IN p_ftr_type  VARCHAR(50)
)
BEGIN
    SELECT DISTINCT
        GeolMinOcc.Site_ID,
        Feature.Ftr_Name,
        GMO_Commodity.Commodity,
        GeolMinOcc.Ftr_Type,
        GeolMinOcc.Last_Updt,
        GMO_ValueMat.Value_Mat
    FROM GeolMinOcc
    JOIN Feature ON Feature.Ftr_ID = GeolMinOcc.Ftr_ID
    JOIN GMO_Commodity ON GMO_Commodity.GeolMinOcc_ID = GeolMinOcc.GeolMinOcc_ID
    LEFT JOIN GMO_ValueMat ON GMO_ValueMat.GeolMinOcc_ID = GeolMinOcc.GeolMinOcc_ID
    WHERE LOWER(GMO_Commodity.Commodity) = LOWER(p_commodity)
      AND LOWER(GeolMinOcc.Ftr_Type) = LOWER(p_ftr_type)
    ORDER BY GeolMinOcc.Site_ID, Feature.Ftr_Name, GMO_ValueMat.Value_Mat;
END //

DELIMITER ;


-- Procedure 2
DELIMITER //

CREATE PROCEDURE sp_clean_resources_indicator ()
BEGIN
    SELECT
        Site_ID,
        Ftr_ID,
        Rsrc_Date,
        CASE
            WHEN Contained LIKE '%.111'
                THEN CAST(SUBSTRING(Contained, 1, CHAR_LENGTH(Contained) - 4) AS DECIMAL(20,4))
            WHEN Contained LIKE '%111' AND Contained NOT LIKE '%.111'
                THEN CAST(SUBSTRING(Contained, 1, CHAR_LENGTH(Contained) - 3) AS DECIMAL(20,4))
            ELSE CAST(Contained AS DECIMAL(20,4))
        END AS Contained,
        Cont_Units
    FROM Resources
    WHERE Contained IS NOT NULL AND Contained <> ''
    ORDER BY Site_ID, Ftr_ID, Rsrc_Date;
END //

DELIMITER ;