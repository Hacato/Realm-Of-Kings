--Perfect Combination - Gray & Juvia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,s.matfilter,2,99,s.matcheck)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetOperation(s.lockop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
 e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_BATTLE_DAMAGE)
 e4:SetCondition(function(e,tp,eg,ep) return ep==1-tp end)
 e4:SetTarget(s.rmtg)
 e4:SetOperation(s.rmop)
 c:RegisterEffect(e4)
end
function s.matfilter(c)
 return c:IsAttribute(ATTRIBUTE_WATER) and not c:IsType(TYPE_TOKEN)
end
function s.matcheck(g)
 return g:IsExists(Card.IsType,1,nil,TYPE_LINK)
end
function s.lockop(e,tp,eg,ep,ev,re,r,rp)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ACTIVATE)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(0,1)
 e1:SetValue(function(e,re) return re:IsSpellTrapEffect() end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsSpellTrap,tp,0,LOCATION_ONFIELD,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Destroy(Duel.GetMatchingGroup(Card.IsSpellTrap,tp,0,LOCATION_ONFIELD,nil),REASON_EFFECT)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1500)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g==0 then return end
 local sg=g:RandomSelect(1-tp,1)
 if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)>0 then Duel.Damage(1-tp,1500,REASON_EFFECT) end
end
