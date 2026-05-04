NOTES Janneke
- oke opzich was wat je deed helemaal prima, maar we gaan het toch anders doen

1) we beginnen eerst met de neurale response creeren
-- we hebben de 8 basis functies en we gaan onderzoeken hoe die op ieder trial reageren
-- voor iedere trial voegen we gaussian noise toe aan elke basis functie, dit is eta
-- eta is die structuur als in het paper (n,0, sd) independent

- Nu weten we dus hoe de neurale response is met eta in reactie op de stimuli (we hebben dus
een trials * basisfunction response), deze neural response gaan we 
nu vertalen naar de voxelsrepsonse

2) voxel response
-- we genereren weights voor iedere voxels (random weights), we hebben dus een 2000 * 8 structuur
-- in principe kan je nu de voxel response genereren, maar we voegen ook nog rho en tau eraan toe
(hier moest je iets opzoeken over normaliseren)

3) in principe is het eind resultaat hetzelfde, met als grote verschil dat we nu direct eta gemaakt hebt ipv
erover the marginaliseren. onze gain manipulatie kan dus ook werken op de basis functies


lognormal ipv gaussian