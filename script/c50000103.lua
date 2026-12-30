--Fleuve d'Étoiles
local s,id=GetID()
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 aux.AddEquipProcedure(c,nil,s.eqfilter)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(function(e,c) return c:GetLevel()*100 end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_DAMAGE_STEP_END)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCondition(s.descon)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
end
function s.eqfilter(c)
 return c:IsSetCard(0x703) and c:IsType(TYPE_RITUAL) and c:IsMonster()
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetHandler():GetEquipTarget()
 local bc=tc and tc:GetBattleTarget()
 return bc and bc:IsLocation(LOCATION_MZONE)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local bc=e:GetHandler():GetEquipTarget():GetBattleTarget()
 e:SetLabelObject(bc)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 local bc=e:GetLabelObject()
 if e:GetHandler():IsRelateToEffect(e) and bc and bc:IsLocation(LOCATION_MZONE) and bc:IsRelateToBattle() then Duel.Destroy(bc,REASON_EFFECT) end
end
