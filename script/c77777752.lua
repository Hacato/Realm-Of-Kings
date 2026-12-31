local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(N.mon))
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_EQUIP);e:SetCode(code);e:SetValue(300);c:RegisterEffect(e) end
 local tg,op=N.search(N.mon,LOCATION_DECK|LOCATION_GRAVE)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_BATTLE_DESTROYING,LOCATION_SZONE,nil,nil,tg,op,function(e,tp,eg) local tc=c:GetEquipTarget();return tc and eg:IsContains(tc) end,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
end
