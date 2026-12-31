local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER),2,2)
 local function f(e,tc) return W.mon(tc) and c:GetLinkedGroup():IsContains(tc) end
 W.field(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,aux.indoval,f)
 W.field(c,EFFECT_CANNOT_REMOVE,LOCATION_MZONE,0,1,1,function(e,tc,tp,r) return (r&REASON_EFFECT)~=0 and f(e,tc) end,EFFECT_FLAG_PLAYER_TARGET)
 W.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) local f2=aux.FaceupFilter(W.xyz);if chk==0 then return Duel.IsExistingTarget(f2,tp,LOCATION_MZONE,0,1,nil) and Duel.GetMatchingGroupCount(aux.FaceupFilter(W.mon),tp,LOCATION_MZONE,0,nil)>=2 end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f2,tp,LOCATION_MZONE,0,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL);local sg=Duel.SelectMatchingCard(tp,aux.FaceupFilter(W.mon),tp,LOCATION_MZONE,0,1,1,tc);if #sg>0 then Duel.Overlay(tc,sg) end end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
end
