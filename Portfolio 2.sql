select *
from [Nashville Housing ]

-- standardize date format--

select saledate,convert(date,saledate)
from [Nashville Housing ];

update [Nashville Housing ]
set SaleDate = convert(date,saledate);

-- Propertyaddress--
select propertyaddress
from [Nashville Housing ]
where PropertyAddress is null; 

select a.ParcelID,a.PropertyAddress,b.ParcelID,b.PropertyAddress,ISNULL(a.propertyaddress,b.PropertyAddress)
from [Nashville Housing ] as a join [Nashville Housing ] as b 
on a.ParcelID = b.ParcelID and a.UniqueID <> b.UniqueID
where a.PropertyAddress is null;

update a
set propertyaddress=ISNULL(a.propertyaddress,b.propertyaddress)
from [Nashville Housing ] as a join [Nashville Housing ] as b 
on a.ParcelID = b.ParcelID and a.UniqueID <> b.UniqueID
where a.PropertyAddress is null;

--breaking address into individual columns 
ALTER TABLE [Nashville Housing]
ADD property_address NVARCHAR(255);

ALTER TABLE [Nashville Housing]
ADD propertycity NVARCHAR(255);

update [Nashville Housing ]
set property_address = SUBSTRING(propertyaddress,1, charindex(',',propertyaddress)-1);

update [Nashville Housing ]
set propertycity= SUBSTRING(propertyaddress,charindex(',',propertyaddress)+1,len(propertyaddress));

select property_address,propertycity
from [Nashville Housing ];

-- owner address
ALTER TABLE [Nashville Housing]
ADD ownercity NVARCHAR(255);

ALTER TABLE [Nashville Housing]
ADD owner_address NVARCHAR(255);

ALTER TABLE [Nashville Housing]
ADD ownerstate NVARCHAR(255);

UPDATE [Nashville Housing]
SET 
  Owner_Address = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
  OwnerCity          = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
  OwnerState         = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);

select owner_address,ownercity,ownerstate
from [Nashville Housing ]; 

--change 1 and 0 to yes and no 
select Distinct(SoldAsVacant),count(SoldAsVacant)
from [Nashville Housing ]
group by soldasVacant;

ALTER TABLE [Nashville Housing]
Alter column soldasvacant nvarchar(255);

update [Nashville Housing ]
set SoldAsVacant = case when SoldAsVacant = '0' then 'no'
when SoldAsVacant = '1' then 'yes'
else SoldAsVacant
end;


-- Remove Duplicates
with Rownumber As
(select *,
		Row_number() over(
		partition By parcelID,
					propertyaddress,
					saleprice,
					saledate,
					legalreference
					order by
					uniqueid)row_num
From [Nashville Housing ])

Delete
from rownumber
where row_num > 1;


--Delete Unusued columns 

Alter table [Nashville Housing ]
drop column owneraddress,taxdistrict,propertyaddress