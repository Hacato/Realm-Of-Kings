local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local tg,op=W.summon(LOCATION_GRAVE)
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_ATTACK_ANNOUNCE,nil,nil,nil,tg,function(e,tp) if Duel.NegateAttack() and (op(e,tp) or 0)>0 then Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE|PHASE_BATTLE,1) end end,function(e,tp) return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil end,nil,CATEGORY_SPECIAL_SUMMON)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
