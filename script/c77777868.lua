--Psybernated Striker Angelica
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.contact(c,p.mon,p.psychic);p.scale(c)
 local e=p.effect(c,nil,EFFECT_TYPE_FIELD,EFFECT_UPDATE_ATTACK,LOCATION_PZONE)
 e:SetTargetRange(LOCATION_MZONE,0);e:SetTarget(aux.TargetBoolFunction(p.mon));e:SetValue(200)
 p.effect(c,2,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_PZONE,1,CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON,nil,nil,nil,s.tg,s.op)
 p.fusion_shared(c,id,0,1,3,false)
 local e1=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_EXTRA_ATTACK_MONSTER);e1:SetValue(1)
 local e2=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_INDESTRUCTABLE_BATTLE);e2:SetValue(1)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(function(c) return p.rmv(c) and Duel.GetMZoneCount(tp,c)>0 end,tp,LOCATION_MZONE,0,1,nil) and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,p.rmv,tp,LOCATION_MZONE,0,1,1,nil)
 if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 then p.selfop(e,tp) end
end
