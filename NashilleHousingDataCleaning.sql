SELECT * 
FROM nashvillehousing

-- Standard Date format
SELECT SaleDate,CONVERT(SaleDate,DATE)
FROM nashvillehousing;

UPDATE nashvillehousing
SET SaleDate = CONVERT(SaleDate,DATE)

ALTER TABLE nashvillehousing
ADD SaleDateConverted DATE;

UPDATE nashvillehousing
SET SaleDateConverted = CONVERT(SaleDate,DATE)

-- populate property address data
SELECT * 
FROM nashvillehousing
WHERE PropertyAddress is NULL

SELECT a.ParcelID,a.PropertyAddress,b.ParcelID,b.PropertyAddress,IFNULL(a.PropertyAddress,b.PropertyAddress)
FROM nashvillehousing a
JOIN nashvillehousing b
ON a.ParcelID = b.ParcelID
AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress is NULL;

UPDATE nashvillehousing a
JOIN nashvillehousing b
ON a.ParcelID = b.ParcelID
AND a.UniqueID <> b.UniqueID
SET a.PropertyAddress = IFNULL(a.PropertyAddress,b.PropertyAddress)
WHERE a.PropertyAddress is NULL

-- breaking out address into individual columns(address,city,state)
SELECT PropertyAddress
FROM nashvillehousing
ORDER BY ParcelID

-- SELECT SUBSTRING(PropertyAddress,1,CHARINDEX(',',PropertyAddress)) AS Address FROM nashvillehousing (SQL SERVER) 
SELECT 
SUBSTRING(PropertyAddress,1,LOCATE(',',PropertyAddress)-1) AS Address1,
SUBSTRING(PropertyAddress,LOCATE(',',PropertyAddress)+1,LENGTH(PropertyAddress)) AS Address2
FROM nashvillehousing

ALTER TABLE nashvillehousing
ADD propertysplitAddress VARCHAR(255)

ALTER TABLE nashvillehousing
ADD propertysplitCity VARCHAR(255)

UPDATE nashvillehousing
SET propertysplitAddress = SUBSTRING(PropertyAddress,1,LOCATE(',',PropertyAddress)-1)

UPDATE nashvillehousing
SET propertysplitCity = SUBSTRING(PropertyAddress,LOCATE(',',PropertyAddress)+1,LENGTH(PropertyAddress))

SELECT * FROM nashvillehousing

SELECT OwnerAddress FROM nashvillehousing

SELECT 
SUBSTRING_INDEX(OwnerAddress,',',1) AS address,
SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress,',',2),',',-1) AS city,
SUBSTRING_INDEX(OwnerAddress,',',-1) AS state
FROM nashvillehousing

ALTER TABLE nashvillehousing
ADD ownersplitAddress VARCHAR(255)

ALTER TABLE nashvillehousing
ADD ownersplitCity VARCHAR(255)

ALTER TABLE nashvillehousing
ADD ownersplitState VARCHAR(255)

UPDATE nashvillehousing
SET ownersplitAddress = SUBSTRING_INDEX(OwnerAddress,',',1)

UPDATE nashvillehousing
SET ownersplitCity = SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress,',',2),',',-1)

UPDATE nashvillehousing
SET ownersplitState = SUBSTRING_INDEX(OwnerAddress,',',-1)

-- change Y and N to Yes and No in "Sold as vancant" field
SELECT DISTINCT SoldAsVacant,COUNT(SoldAsVacant)
FROM nashvillehousing
GROUP BY SoldAsVacant

-- SELECT SoldAsVacant,COUNT(SoldAsVacant)
-- FROM nashvillehousing
-- GROUP BY SoldAsVacant
SELECT SoldAsVacant,
CASE 
	WHEN SoldAsVacant = 'Y' THEN
		'Yes'
	WHEN SoldAsVacant = 'N' THEN
		'No'
	ELSE
		SoldAsVacant
END AS SoldAsVacantNew
FROM nashvillehousing

UPDATE nashvillehousing
SET SoldAsVacant = CASE 
	WHEN SoldAsVacant = 'Y' THEN
		'Yes'
	WHEN SoldAsVacant = 'N' THEN
		'No'
	ELSE
		SoldAsVacant
END

SELECT * FROM nashvillehousing WHERE SoldAsVacant = 'Y' OR SoldAsVacant = 'N'

-- REMOVE DUPLICATE
DROP TEMPORARY TABLE  IF EXISTS DuplicateIDs;

CREATE TEMPORARY TABLE DuplicateIDs AS
SELECT UniqueID
FROM(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY
ParcelID,
SaleDate,
PropertyAddress,
SalePrice,
LegalReference
ORDER BY UniqueID
) AS row_num
FROM nashvillehousing
) AS RankedData
WHERE row_num > 1;

SELECT * FROM DuplicateIDs;

CREATE TABLE nashvillehousing_backup AS
SELECT *
FROM nashvillehousing;

DELETE nh
FROM nashvillehousing AS nh
JOIN DuplicateIDs AS du
ON nh.UniqueID = du.UniqueID

-- delete unused columns
SELECT * FROM nashvillehousing

ALTER TABLE nashvillehousing
DROP COLUMN PropertyAddress,
DROP COLUMN OwnerAddress,
DROP COLUMN TaxDistrict