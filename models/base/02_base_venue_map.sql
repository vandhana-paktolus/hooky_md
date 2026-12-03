-- BASE (typed list): Toast restaurant name -> report venue name. 'EsVedra Test Kitchen' is left out on purpose.
CREATE OR REPLACE TABLE base.base_venue_map AS
SELECT * FROM (VALUES
 ('Es Vedra Nashville',                 'Nashville'),
 ('Hooky Entertainment Addison',        'Addison'),
 ('Hooky Entertainment Baytown',        'Baytown'),
 ('Hooky Entertainment Cary',           'Cary'),
 ('Hooky Entertainment Delray',         'Delray Beach'),
 ('Hooky Entertainment Fredericksburg', 'Fredericksburg'),
 ('Hooky Entertainment Homestead',      'Homestead'),
 ('Hooky Entertainment Hutto',          'Hutto'),
 ('Hooky Entertainment Southlake',      'Southlake'),
 ('Hooky Entertainment Waxahachie',     'Waxahachie'),
 ('Showbiz Edmond 2',                   'Edmond'),
 ('Showbiz Fall Creek 2',               'Fall Creek'),
 ('Showbiz Kingwood 2',                 'Kingwood'),
 ('Showbiz Liberty Lakes 2',            'Liberty Lakes'),
 ('TSGS Tyler',                         'Tyler'),
 ('Violet Crown Austin',                'VC Austin'),
 ('Violet Crown Charlottesville',       'VC Charlottesville'),
 ('Violet Crown Dallas',                'VC Dallas')
) AS t(toast_restaurant_name, venue);
