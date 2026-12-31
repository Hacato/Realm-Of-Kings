local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 local tg,op=B.search(B.mon,LOCATION_DECK,2)
 local e=B.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,nil,function(e,tp)
  if c:IsRelateToEffect(e) and Duel.IsExistingMatchingCard(function(tc) return B.mon(tc) and tc:IsAbleToHand() end,tp,LOCATION_DECK,0,2,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) and op(e,tp) then B.shufflehand(tp,2) end
 end,nil,nil,CATEGORY_TOHAND|CATEGORY_TODECK);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Ritual.CreateProc(c,RITPROC_GREATER,B.rit,nil,aux.Stringid(id,1));e2:SetType(EFFECT_TYPE_IGNITION);e2:SetRange(LOCATION_FZONE);e2:SetCountLimit(2);c:RegisterEffect(e2)
end
