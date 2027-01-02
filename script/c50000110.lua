--The Hidden Power: Walui-Fusion !
local s,id=GetID()
function s.initial_effect(c)
	--The printed effect restricts materials, not the Fusion Monster itself.
	local e1=Fusion.CreateSummonEff(c,nil,Fusion.OnFieldMat(aux.FilterBoolFunction(Card.IsSetCard,0x704)))
	c:RegisterEffect(e1)
end
s.listed_series={0x704}
