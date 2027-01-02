--Fancy HERO Amalia Darkwing
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000383,800000387)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EVENT_SPSUMMON)
 e2:SetCondition(function(e,tp,eg,ep) return ep==1-tp and Duel.GetCurrentChain()==0 end)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_DIRECT_ATTACK)
 e3:SetCondition(function(e) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsAttribute,ATTRIBUTE_DARK),e:GetHandlerPlayer(),0,LOCATION_MZONE,1,nil) end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e4)
end
s.listed_series={0x9008}
s.listed_names={800000383,800000387}
function s.filter(c) return c:IsSetCard(0x9008) and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,#eg,0,0)
end
function s.op(e,tp,eg)
 Duel.NegateSummon(eg)
 Duel.Destroy(eg,REASON_EFFECT)
end
