local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 local tg,op=R.search(R.mon,LOCATION_DECK)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,id,tg,op,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local g=c:GetEquipGroup()
  if chk==0 then return #g>0 and not g:IsExists(aux.NOT(Card.IsAbleToGraveAsCost),1,nil) end
  Duel.SendtoGrave(g,REASON_COST)
 end,CATEGORY_TOHAND|CATEGORY_SEARCH)
end
