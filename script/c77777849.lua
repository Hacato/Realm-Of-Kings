--Mystic Fauna Terrier
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.recycle(c)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_HAND,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,function(e,tp,eg) return eg:IsExists(function(c) return c:IsControler(tp) and m.face(c) end,1,nil) end,nil,m.selftg,m.selfop)
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_BE_MATERIAL,nil,1,CATEGORY_TOHAND,EFFECT_FLAG_DELAY,{1,id},function(e,tp,eg,ep,ev,re,r,rp)
  local sc=e:GetHandler():GetReasonCard();return (r&REASON_SYNCHRO)~=0 and sc and sc:IsLevelBelow(3)
 end,nil,nil,function(e,tp) local c=e:GetHandler();if c:IsRelateToEffect(e) and c:IsAbleToHand() then Duel.SendtoHand(c,nil,REASON_EFFECT) end end)
end
s.listed_series={0x40a}
