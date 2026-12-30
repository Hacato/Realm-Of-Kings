-- Saint Seiya helper, compatible with the original source pack.
function Auxiliary.BronzeClothSaintMatch(ec,saint_code)
 return ec and (ec:IsCode(saint_code) or ec:IsCode(922100303))
end
