--Fantastic Knight - Dragoness
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,function(c,fc,sumtype,tp) return c:IsType(TYPE_FUSION) and c:IsSetCard(0x9008,fc,sumtype,tp) end,function(c,fc,sumtype,tp) return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON,fc,sumtype,tp) end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EVENT_CHAINING)
 e2:SetCondition(s.negcon)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
s.listed_series={0x9008}
function s.hero(c) return c:IsMonster() and (c:IsSetCard(0x9008) or c:IsRace(RACE_DRAGON)) end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsChainDisablable(ev) then return false end
 local ex,g,n,p,loc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
 return ex and g and g:IsContains(e:GetHandler()) and n==#g
end
function s.filter(c) return s.hero(c) and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil):GetFirst()
 e:SetLabel(math.max(0,tc:GetAttack()))
 Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
 if re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,e:GetLabel())
end
function s.op(e,tp,eg,ep,ev,re)
 if not Duel.NegateEffect(ev) then return end
 local tc=re:GetHandler()
 if tc:IsRelateToEffect(re) and Duel.Destroy(tc,REASON_EFFECT)>0 then Duel.Damage(1-tp,e:GetLabel(),REASON_EFFECT) end
end
function s.spfilter(c,e,tp)
 return c:IsFaceup() and s.hero(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
