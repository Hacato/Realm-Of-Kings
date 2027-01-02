local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 local function extrafil(e,tp) return Duel.GetMatchingGroup(aux.NecroValleyFilter(function(tc) return B.mon(tc) and tc:HasLevel() and tc:IsAbleToRemove() end),tp,LOCATION_GRAVE,0,nil) end
 local function extraop(g,e,tp) local gy=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE);g:Sub(gy);if #gy>0 then Duel.Remove(gy,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) end;if #g>0 then Duel.ReleaseRitualMaterial(g) end end
 Ritual.AddProcGreater(c,B.rit,nil,nil,extrafil,extraop)
 local f=function(tc) return B.mon(tc) and tc:IsAbleToHand() end
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_GRAVE,0,2,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectTarget(tp,f,tp,LOCATION_GRAVE,0,2,2,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
 end,function(e,tp) local g=Duel.GetTargetCards(e);if #g==2 and Duel.SendtoHand(g,nil,REASON_EFFECT)==2 then Duel.ConfirmCards(1-tp,g);B.shufflehand(tp,1) end end,nil,Cost.SelfBanish,CATEGORY_TOHAND|CATEGORY_TODECK,EFFECT_FLAG_CARD_TARGET)
end
