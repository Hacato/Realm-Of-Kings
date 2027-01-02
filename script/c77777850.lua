--Mystic Fauna Winger
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.recycle(c)
 m.handproc(c,id,LOCATION_HAND|LOCATION_GRAVE,function(e,tp) return Duel.IsExistingMatchingCard(m.face,tp,LOCATION_MZONE,0,1,nil) end,function(e,tp,eg,ep,ev,re,r,rp,c)
  c=e:GetHandler()
  if c:IsLocation(LOCATION_GRAVE) then local e1=Effect.CreateEffect(c);e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT);e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);e1:SetValue(LOCATION_REMOVED);e1:SetReset(RESET_EVENT|RESETS_REDIRECT);c:RegisterEffect(e1,true) end
 end)
end
s.listed_series={0x40a}
