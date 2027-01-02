--Kashtira Samuel
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_HAND)
 e1:SetCondition(function(e,c) if c==nil then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_REMOVE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetTarget(s.evtg)
 e2:SetOperation(s.evop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,3))
 e3:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_REMOVE)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
 e3:SetTarget(s.selftg)
 e3:SetOperation(s.selfop)
 c:RegisterEffect(e3)
end
s.listed_series={SET_KASHTIRA}
function s.ownfilter(c,e,tp) return c:IsSetCard(SET_KASHTIRA) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.ownok(e,tp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.ownfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
function s.oppok(tp) return Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0 and Duel.GetDecktopGroup(1-tp,1):GetFirst():IsAbleToRemove(tp,POS_FACEDOWN) end
function s.evtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local b1=eg:IsExists(Card.IsOwner,1,nil,tp) and s.ownok(e,tp)
 local b2=eg:IsExists(Card.IsOwner,1,nil,1-tp) and s.oppok(tp)
 if chk==0 then return b1 or b2 end
 e:SetLabel((eg:IsExists(Card.IsOwner,1,nil,tp) and 1 or 0)|(eg:IsExists(Card.IsOwner,1,nil,1-tp) and 2 or 0))
 e:SetCategory((b1 and CATEGORY_SPECIAL_SUMMON or 0)|(b2 and CATEGORY_REMOVE or 0))
 if b1 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED) end
 if b2 then Duel.SetOperationInfo(0,CATEGORY_REMOVE,Duel.GetDecktopGroup(1-tp,1),1,1-tp,LOCATION_DECK) end
end
function s.evop(e,tp)
 if e:GetLabel()&1~=0 and s.ownok(e,tp) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ownfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end
 if e:GetLabel()&2~=0 and s.oppok(tp) then Duel.Remove(Duel.GetDecktopGroup(1-tp,1),POS_FACEDOWN,REASON_EFFECT) end
end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_REMOVED)
end
function s.selfop(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,1-tp,LOCATION_HAND,0,nil,1-tp,POS_FACEDOWN)
 if #g>0 and Duel.SelectYesNo(1-tp,aux.Stringid(id,4)) then
  Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)
  local sg=g:Select(1-tp,1,1,nil)
  if Duel.Remove(sg,POS_FACEDOWN,REASON_EFFECT)>0 then return end
 end
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
