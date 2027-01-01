local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND) e:SetCountLimit(1,{id,0}) e:SetCondition(s.spcon) e:SetTarget(s.sptg) e:SetOperation(s.spop) c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c) e1:SetDescription(aux.Stringid(id,0)) e1:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_IGNITION) e1:SetRange(LOCATION_MZONE) e1:SetCountLimit(1,{id,1})
 e1:SetCondition(s.con) e1:SetCost(s.cost) e1:SetTarget(s.tg) e1:SetOperation(s.op) c:RegisterEffect(e1)
end
s.listed_series={0x801}
function s.rel(c,tp) return c:IsSetCard(0x801) and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end
function s.spcon(e,c)
 if not c then return true end local tp=c:GetControler()
 return Duel.CheckReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,c,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,e:GetHandler(),tp)
 if #g==0 then return false end g:KeepAlive() e:SetLabelObject(g) return true
end
function s.spop(e,tp) local g=e:GetLabelObject() Duel.Release(g,REASON_COST) g:DeleteGroup() end
function s.con(e,tp) return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_FZONE,LOCATION_FZONE,1,nil) end
function s.cf(c) return c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.cf,tp,LOCATION_HAND,0,nil)
 if chk==0 then return #g>=2 and g:IsExists(Card.IsRace,1,nil,RACE_WYRM) end
 local sg=g:FilterSelect(tp,Card.IsRace,1,1,nil,RACE_WYRM) sg:Merge(g:Select(tp,1,1,sg:GetFirst()))
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.df(c) return c:IsFaceup() and c:HasLevel() and c:IsLevelBelow(8) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.df,tp,0,LOCATION_MZONE,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0) Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*300)
end
function s.op(e,tp) local g=Duel.GetMatchingGroup(s.df,tp,0,LOCATION_MZONE,nil) local n=Duel.Destroy(g,REASON_EFFECT)
 if n>0 then Duel.Damage(1-tp,n*300,REASON_EFFECT) end end
