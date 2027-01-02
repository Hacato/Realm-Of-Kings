local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,10,2);W.single(c,EFFECT_UPDATE_ATTACK,function() return c:GetOverlayCount()*100 end);W.single(c,EFFECT_IMMUNE_EFFECT,function(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() end)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return #Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)-1>0 end end,function(e,tp) if Duel.Destroy(Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)-c,REASON_EFFECT)>0 then local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CHANGE_DAMAGE);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET);es:SetTargetRange(0,1);es:SetValue(function(e,re,val,r) return (r&REASON_BATTLE)~=0 and 0 or val end);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp) end end,function(e) return c:IsSummonType(SUMMON_TYPE_XYZ) end,nil,CATEGORY_DESTROY,EFFECT_FLAG_DELAY)
 local tg,op=W.summon(LOCATION_GRAVE);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,{id,1},tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
 W.pop(c,"ban",false,LOCATION_ONFIELD,false,nil,nil,Cost.DetachFromSelf(2),{id,2},LOCATION_MZONE,function(e,tp) W.add(tp,W.rankspell,LOCATION_DECK) end)
end
