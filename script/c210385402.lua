-- Oil Spill Fusion — source restoration
local s,id=GetID()
function s.initial_effect(c)
 local e1=Fusion.CreateSummonEff({handler=c,fusfilter=s.filter,extrafil=s.fextra,extratg=s.extratg})
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 c:RegisterEffect(e1)
end
s.listed_names={210385308}
s.listed_series={SET_BONDING,SET_FUSION}
function s.filter(c)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO) and c:IsAttribute(ATTRIBUTE_WATER)
end
function s.fcheck(tp,sg,fc)
 return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=1
end
function s.fextra(e,tp,mg)
 if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,210385308),tp,LOCATION_FZONE,LOCATION_FZONE,1,nil) then
  return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToGrave),tp,LOCATION_DECK,0,nil),s.fcheck
 end
 return nil
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,210385308),tp,LOCATION_FZONE,LOCATION_FZONE,1,nil) then
  Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
 end
end
