--Fancy Trident — staged, creator source SWJT024
local s,id=GetID()
local AQUAMARIE=800000379
s.listed_names={AQUAMARIE}
function s.initial_effect(c)
 aux.AddEquipProcedure(c,0,function(tc,e,tp) return tc:IsCode(AQUAMARIE) and tc:IsControler(tp) end)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_SET_ATTACK_FINAL)
 e1:SetValue(function(e,tc) return tc:GetAttack()*2 end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DRAW)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_BATTLE_DAMAGE)
 e3:SetRange(LOCATION_SZONE)
 e3:SetCondition(s.drawcon)
 e3:SetTarget(s.drawtg)
 e3:SetOperation(s.drawop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_EQUIP)
 e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
 e4:SetValue(1)
 c:RegisterEffect(e4)
end
function s.drawcon(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetHandler():GetEquipTarget()
 return tc and eg:IsContains(tc) and ep==1-tp and ev>0
end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drawop(e,tp,eg,ep,ev,re,r,rp)
 if e:GetHandler():IsRelateToEffect(e) then Duel.Draw(tp,1,REASON_EFFECT) end
end
