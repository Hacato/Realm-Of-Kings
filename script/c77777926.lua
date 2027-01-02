local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,W.mon,2,2)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_SPSUMMON_SUCCESS,nil,nil,nil,nil,function(e,tp) Pendulum.GrantAdditionalPendulumSummon(c,W.mon,tp,LOCATION_HAND|LOCATION_EXTRA,aux.Stringid(id,0),aux.Stringid(id,0),id) end,function(e) return c:IsSummonType(SUMMON_TYPE_LINK) end)
 W.field(c,EFFECT_UPDATE_ATTACK,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,500,function(e,tc) return W.mon(tc) and c:GetLinkedGroup():IsContains(tc) end)
 W.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(W.xyz),tp,LOCATION_MZONE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,aux.FaceupFilter(W.xyz),tp,LOCATION_MZONE,0,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) then Duel.Overlay(tc,c) end end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
end
