--Best Girlfriend - Juvia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_WATER),3,3)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCondition(s.condition)
 e:SetValue(1)
 c:RegisterEffect(e)
 local e1=e:Clone()
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetValue(aux.tgoval)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_DIRECT_ATTACK)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_REMOVE|CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_BATTLE_DAMAGE)
 e3:SetCondition(function(e,tp,eg,ep) return ep==1-tp end)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
s.listed_names={50000320}
function s.condition(e)
 return e:GetHandler():GetLinkedGroup():IsExists(aux.FaceupFilter(Card.IsCode,50000320),1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
function s.operation(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g==0 then return end
 local tc=g:RandomSelect(tp,1):GetFirst()
 if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and tc:IsMonster() then Duel.Damage(1-tp,1000,REASON_EFFECT) end
end
