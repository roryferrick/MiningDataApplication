-- Create Final cobalt Database

DROP DATABASE IF EXISTS cobalt;
CREATE DATABASE cobalt CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cobalt;

-- Reference Tables

CREATE TABLE Feature (
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Ftr_Name   VARCHAR(255),
    PRIMARY KEY (Ftr_ID)
) ENGINE = InnoDB;

CREATE TABLE Reference (
    Ref_ID     VARCHAR(255) NOT NULL,
    citation   TEXT,
    PRIMARY KEY (Ref_ID)
) ENGINE = InnoDB;


-- Parent Tables

CREATE TABLE Loc_Poly (
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Site_ID    VARCHAR(20),
    Last_Updt  VARCHAR(15),
    Area_SqKm  VARCHAR(20),
    Area_Acres VARCHAR(20),
    Remarks    TEXT,
    PRIMARY KEY (Ftr_ID),
    CONSTRAINT fk_LocPoly_Feature
        FOREIGN KEY (Ftr_ID) REFERENCES Feature(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE Loc_Pt (
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Ref_ID     VARCHAR(255),
    Site_ID    VARCHAR(20),
    Last_Updt  VARCHAR(15),
    Ftr_Group  VARCHAR(50),
    Ftr_Type   VARCHAR(50),
    Lat_WGS84  VARCHAR(20),
    Long_WGS84 VARCHAR(20),
    Pt_Def     VARCHAR(255),
    Poly_Def   VARCHAR(255),
    State      VARCHAR(5),
    Loc_Scale  VARCHAR(50),
    Loc_Date   VARCHAR(15),
    Ref_Detail VARCHAR(255),
    Loc_Poly   VARCHAR(5),
    Remarks    TEXT,
    PRIMARY KEY (Ftr_ID),
    CONSTRAINT fk_LocPt_Feature
        FOREIGN KEY (Ftr_ID) REFERENCES Feature(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_LocPt_Reference
        FOREIGN KEY (Ref_ID) REFERENCES Reference(Ref_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GeolMinOcc (
    GeolMinOcc_ID INT          NOT NULL AUTO_INCREMENT,
    Ftr_ID        VARCHAR(20)  NOT NULL,
    Ref_ID        VARCHAR(255),
    Site_ID       VARCHAR(20),
    Last_Updt     VARCHAR(15),
    Ftr_Type      VARCHAR(50),
    Min_Age       VARCHAR(50),
    Host_Age      VARCHAR(50),
    Remarks       TEXT,
    PRIMARY KEY (GeolMinOcc_ID),
    CONSTRAINT fk_GMO_Feature
        FOREIGN KEY (Ftr_ID) REFERENCES Feature(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_GMO_Reference
        FOREIGN KEY (Ref_ID) REFERENCES Reference(Ref_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE Production (
    Site_ID    VARCHAR(20)  NOT NULL,
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Material   VARCHAR(50)  NOT NULL,
    Ref_ID     VARCHAR(255) NOT NULL,
    Last_Updt  VARCHAR(15),
    Assoc_Deep VARCHAR(20),
    Year_From  VARCHAR(10),
    Year_To    VARCHAR(10),
    Mat_Type   VARCHAR(50),
    Mat_Amount VARCHAR(50),
    Mat_Units  VARCHAR(50),
    Grade      VARCHAR(50),
    Grade_Unit VARCHAR(50),
    CutOffGrad VARCHAR(50),
    CutOffUnits VARCHAR(50),
    Contained  VARCHAR(50),
    Cont_Units VARCHAR(50),
    Rcvry_Amt  VARCHAR(50),
    Rcvry_Unit VARCHAR(50),
    Prod_USD   VARCHAR(50),
    Ref_Detail VARCHAR(255),
    Remarks    TEXT,
    PRIMARY KEY (Site_ID, Ftr_ID, Material, Ref_ID),
    CONSTRAINT fk_Prod_Feature
        FOREIGN KEY (Ftr_ID) REFERENCES Feature(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_Prod_Reference
        FOREIGN KEY (Ref_ID) REFERENCES Reference(Ref_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE Resources (
    Resource_ID         INT          NOT NULL AUTO_INCREMENT,
    Ftr_ID              VARCHAR(20)  NOT NULL,
    Ref_ID              VARCHAR(255),
    Site_ID             VARCHAR(20),
    Material            VARCHAR(50),
    Last_Updt           VARCHAR(15),
    Rsrc_Date           VARCHAR(20),
    Mat_Type            VARCHAR(50),
    Mat_Amount          VARCHAR(50),
    Grade               VARCHAR(50),
    Mat_Units           VARCHAR(50),
    Grade_Unit          VARCHAR(50),
    CutOffUnits         VARCHAR(100),
    Cont_Units          VARCHAR(50),
    CutOffGrad          VARCHAR(50),
    Contained           VARCHAR(50),
    Rsrc_Class          VARCHAR(100),
    Rsrc_Descr          VARCHAR(255),
    Rsrc_Code           VARCHAR(50),
    Ref_Detail          VARCHAR(255),
    Remarks             TEXT,
    PRIMARY KEY (Resource_ID),
    CONSTRAINT fk_Res_Feature
        FOREIGN KEY (Ftr_ID) REFERENCES Feature(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_Res_Reference
        FOREIGN KEY (Ref_ID) REFERENCES Reference(Ref_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;


-- Child tables for multi-valued attributes

-- Loc_Pt children (3)

CREATE TABLE Loc_Pt_OtherName (
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Other_Name VARCHAR(255) NOT NULL,
    PRIMARY KEY (Ftr_ID, Other_Name),
    CONSTRAINT fk_OtherName_LocPt
        FOREIGN KEY (Ftr_ID) REFERENCES Loc_Pt(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE Loc_Pt_County (
    Ftr_ID  VARCHAR(20)  NOT NULL,
    County  VARCHAR(100) NOT NULL,
    PRIMARY KEY (Ftr_ID, County),
    CONSTRAINT fk_County_LocPt
        FOREIGN KEY (Ftr_ID) REFERENCES Loc_Pt(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE Loc_Pt_Commodity (
    Ftr_ID    VARCHAR(20) NOT NULL,
    Commodity VARCHAR(50) NOT NULL,
    PRIMARY KEY (Ftr_ID, Commodity),
    CONSTRAINT fk_LocPtCommodity_LocPt
        FOREIGN KEY (Ftr_ID) REFERENCES Loc_Pt(Ftr_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- GeolMinOcc children (8)

CREATE TABLE GMO_ValueMat (
    GeolMinOcc_ID INT          NOT NULL,
    Value_Mat     VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Value_Mat),
    CONSTRAINT fk_ValueMat_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_AssocMat (
    GeolMinOcc_ID INT          NOT NULL,
    Assoc_Mat     VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Assoc_Mat),
    CONSTRAINT fk_AssocMat_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_MinStyle (
    GeolMinOcc_ID INT          NOT NULL,
    Min_Style     VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Min_Style),
    CONSTRAINT fk_MinStyle_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_HostAge (
    GeolMinOcc_ID INT         NOT NULL,
    Host_Age      VARCHAR(50) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Host_Age),
    CONSTRAINT fk_HostAge_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_HostName (
    GeolMinOcc_ID INT          NOT NULL,
    Host_Name     VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Host_Name),
    CONSTRAINT fk_HostName_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_HostLitho (
    GeolMinOcc_ID INT          NOT NULL,
    Host_Litho    VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Host_Litho),
    CONSTRAINT fk_HostLitho_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_Alteration (
    GeolMinOcc_ID INT          NOT NULL,
    Alteration    VARCHAR(255) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Alteration),
    CONSTRAINT fk_Alteration_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE GMO_Commodity (
    GeolMinOcc_ID INT         NOT NULL,
    Commodity     VARCHAR(50) NOT NULL,
    PRIMARY KEY (GeolMinOcc_ID, Commodity),
    CONSTRAINT fk_GMOCommodity_GMO
        FOREIGN KEY (GeolMinOcc_ID) REFERENCES GeolMinOcc(GeolMinOcc_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Production child

CREATE TABLE Production_RefID (
    Site_ID    VARCHAR(20)  NOT NULL,
    Ftr_ID     VARCHAR(20)  NOT NULL,
    Material   VARCHAR(50)  NOT NULL,
    Ref_ID     VARCHAR(255) NOT NULL,
    PRIMARY KEY (Site_ID, Ftr_ID, Material, Ref_ID),
    CONSTRAINT fk_ProdRefID_Production
        FOREIGN KEY (Site_ID, Ftr_ID, Material, Ref_ID)
        REFERENCES Production(Site_ID, Ftr_ID, Material, Ref_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

