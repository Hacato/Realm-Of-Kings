local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 B.ritbase(c);B.pend(c)
 local f=function(tc) return tc:IsRace(RACE_PLANT) and tc:HasLevel() and not tc:IsPublic() end
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,0,nil,nil,function(e,tp)
  local tc=e:GetLabelObject();if not tc or not tc:IsLocation(LOCATION_HAND) or not tc:IsControler(tp) then return end
  local lv=Duel.AnnounceNumber(tp,5,6,7,8)
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_CHANGE_LEVEL);ef:SetValue(lv);ef:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD));tc:RegisterEffect(ef);Duel.ShuffleHand(tp)
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
  Duel.ConfirmCards(1-tp,tc);e:SetLabelObject(tc)
 end,CATEGORY_LVCHANGE)
 B.pop(c,id,1,true)
 B.negate(c,id,2,function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsMonsterEffect() end,nil,false,false)
end
