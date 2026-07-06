USE BUDT703_Project_0506_05


-- Add Offense Category to the Offense Table

ALTER TABLE offense
ADD offenseCategory VARCHAR(50);

UPDATE offense
SET offenseCategory = CASE
    WHEN offensedescription LIKE '%ASSAULT%' 
         OR offensedescription LIKE '%HOMICIDE%' 
         OR offensedescription LIKE '%MURDER%' 
         OR offensedescription LIKE '%MALICIOUS WOUNDING%' 
         OR offensedescription LIKE '%STAB%' THEN 'Violent Crimes'

    WHEN offensedescription LIKE '%RAPE%' 
         OR offensedescription LIKE '%SEXUAL%' 
         OR offensedescription LIKE '%INDECENT EXPOSURE%' 
         OR offensedescription LIKE '%VOYEURISM%'
         OR offensedescription LIKE '%SODOMY%'
         OR offensedescription LIKE '%ENTICING A CHILD%' THEN 'Sexual Offenses'

    WHEN offensedescription LIKE '%THEFT%' 
         OR offensedescription LIKE '%LARCENY%' 
         OR offensedescription LIKE '%ROBBERY%' 
         OR offensedescription LIKE '%RECEIVING STOLEN PROPERTY%'
         OR offensedescription LIKE '%STOLEN PROPERTY%' THEN 'Theft / Property Crimes'

    WHEN offensedescription LIKE '%BURGLARY%' 
         OR offensedescription LIKE '%TRESPASS%' 
         OR offensedescription LIKE '%UNLAWFUL ENTRY%' THEN 'Burglary / Trespass'

    WHEN offensedescription LIKE '%VANDALISM%' 
         OR offensedescription LIKE '%DESTRUCTION OF PROPERTY%' 
         OR offensedescription LIKE '%DEFACING%' 
         OR offensedescription LIKE '%MALICIOUS BURNING%'
         OR offensedescription LIKE '%ARSON%'
         OR offensedescription LIKE '%DISARMING A LAW ENFORCEMENT OFFICER%'
         OR offensedescription LIKE '%TAMPER/BANDE/SET VEHICLE%' 
         OR offensedescription LIKE '%MALICIOUS DESTRUCTION%'
         OR offensedescription LIKE '%INTENTIONALLY DAMAGE%' 
         OR offensedescription LIKE '%DAMAGE OF PROPERTY%' THEN 'Vandalism / Property Damage'

    WHEN offensedescription LIKE '%DRUG%' 
         OR offensedescription LIKE '%CONTROLLED %SUBSTANCE%'
         OR offensedescription LIKE '%CONTROLLED %SUSBTANCE%'
         OR offensedescription LIKE '%MARIJUANA%' 
         OR offensedescription LIKE '%CDS%' 
         OR offensedescription LIKE '%POSSESSION WITH INTENT TO DISTRIBUTE%'
         OR offensedescription LIKE '%NARCOTICS%' THEN 'Drug Offenses'

    WHEN offensedescription LIKE '%ALCOHOL%'
         OR offensedescription LIKE '%DRINKING IN PUBLIC%' THEN 'Alcohol Offenses'

    WHEN offensedescription LIKE '%DISORDERLY%' 
         OR offensedescription LIKE '%URINAT%' 
         OR offensedescription LIKE '%DEFECAT%' 
         OR offensedescription LIKE '%FIGHT%' 
         OR offensedescription LIKE '%DRUNK%' 
         OR offensedescription LIKE '%DISTURB%PEACE%' 
         OR offensedescription LIKE '%PANHANDLING%' 
         OR offensedescription LIKE '%VAGRANCY%' 
         OR offensedescription LIKE '%STOP/INTERFERE%' 
         OR offensedescription LIKE '%FAIL/REFUSE TO IDENTIFY%' 
         OR offensedescription LIKE '%GETTING UPON ENGINE%' THEN 'Disorderly / Public Disturbance'

    WHEN offensedescription LIKE '%WEAPON%' 
         OR offensedescription LIKE '%FIREARM%' 
         OR offensedescription LIKE '%HANDGUN%' 
         OR offensedescription LIKE '%POSSESSION OF BURGLARIOUS TOOLS%'
         OR offensedescription LIKE '%POSSESS/DISCHARGE PISTOL%'
         OR offensedescription LIKE '%POSSESSION OF DESTRUCTIVE DEVICE%'
         OR offensedescription LIKE '%POSSESSION OF UNREGISTERED AMMUNITION%'
         OR offensedescription LIKE '%AMMO%'
         OR offensedescription LIKE '%MANUFACTURE OR POSSESSION OF DESTRUCTIVE DEVICE%' THEN 'Weapons / Dangerous Items'

    WHEN offensedescription LIKE '%DRIVING%' 
         OR offensedescription LIKE '%CARJACK%' 
         OR offensedescription LIKE '%OPERATING A MOTOR VEHICLE%' 
         OR offensedescription LIKE '%FLEEING FROM THE SCENE%' 
         OR offensedescription LIKE '%UNLAWFUL TAKING OF A MOTOR VEHICLE%' 
         OR offensedescription LIKE '%HIT AND RUN%' 
         OR offensedescription LIKE '%UNAUTHORIZED USE OF VEHICLES%' THEN 'Traffic / Vehicle Offenses'

    WHEN offensedescription LIKE '%FARE EVASION%' 
         OR offensedescription LIKE '%REFUSE TO LEAVE BUS%' THEN 'Fare Evasion'

    WHEN offensedescription LIKE '%FRAUD%' 
         OR offensedescription LIKE '%FORGERY%' 
         OR offensedescription LIKE '%FALSE INFORMATION%' 
         OR offensedescription LIKE '%IMPERSONATION%' 
         OR offensedescription LIKE '%FALSIFY%' 
         OR offensedescription LIKE '%COUNTERFEIT%' 
         OR offensedescription LIKE '%CREDIT CARD%' THEN 'Fraud / Identity Offenses'

    WHEN offensedescription LIKE '%WARRANT%' 
         OR offensedescription LIKE '%OBSTRUCTION OF JUSTICE%' 
         OR offensedescription LIKE '%RESISTING%ARREST%' 
         OR offensedescription LIKE '%ESCAPE FROM INSTITUTION%' 
         OR offensedescription LIKE '%OBSTRUCTING JUSTICE%' 
         OR offensedescription LIKE '%FAILING%IDENTIFY%' 
         OR offensedescription LIKE '%FUGITIVE FROM JUSTICE%' THEN 'Justice / Legal Obstruction'

    WHEN offensedescription LIKE '%KIDNAPPING%' 
         OR offensedescription LIKE '%ABDUCTION%' THEN 'Kidnapping / Abduction'

    WHEN offensedescription LIKE '%ANIMAL CRUELTY%' 
         OR offensedescription LIKE '%CRUELTY TO CHILDREN%' 
         OR offensedescription LIKE '%FAMILY- CONTRIBUTE TO DELINQUENCY%' 
         OR offensedescription LIKE '%CHILD ABUSE%' THEN 'Abuse / Neglect'

    WHEN offensedescription LIKE '%THREAT%' 
         OR offensedescription LIKE '%INTIMIDATION%' 
         OR offensedescription LIKE '%HARASSMENT%' 
         OR offensedescription LIKE '%STALKING%' 
         OR offensedescription LIKE '%MENACING%' THEN 'Threats / Harassment / Stalking'

    WHEN offensedescription LIKE '%LITTER%' 
         OR offensedescription LIKE '%SMOKING%' 
         OR offensedescription LIKE '%VENDING WITHOUT A LICENSE%' 
         OR offensedescription LIKE '%TAXICAB REGULATIONS%' THEN 'Minor Public Offenses'

    ELSE 'Other / Not Listed'
END;
