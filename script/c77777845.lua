--Mystic Fauna Husky
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.recycle(c)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_ATTACK_ANNOUNCE,LOCATION_HAND,0,CATEGORY_SPECIAL_SUMMON,nil,nil,function(e,tp) local tc=Duel.GetAttackTarget();return tc and tc:IsControler(tp) and m.face(tc) end,nil,m.selftg,function(e,tp)
 if (m.selfop(e,tp) or 0)>0 and Duel.NegateAttack() then Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE|PHASE_BATTLE_STEP,1) end
 end)
end
s.listed_series={0x40a}
