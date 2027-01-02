--Restless Nemleria
local s,id=GetID()
local dream=70155677
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,nil,10,2)
 Pendulum.AddProcedure(c,false)
 c:SetSPSummonOnce(id)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_FIELD)
 e0:SetDescription(aux.Stringid(id,0))
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_PROC)
 e0:SetRange(LOCATION_EXTRA)
 e0:SetCondition(s.proccon)
 e0:SetTarget(s.proctg)
 e0:SetOperation(s.procop)
 e0:SetValue(SUMMON_TYPE_XYZ)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_EXTRA|LOCATION_ONFIELD)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
 e1:SetValue(dream)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetCost(s.thcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
s.listed_names={dream}
s.listed_series={SET_NEMLERIA}
function s.matfilter(tc,c,tp)
 return tc:IsFaceup() and tc:IsOriginalCodeRule(dream) and tc:IsCanBeXyzMaterial(c,tp) and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
function s.proccon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 if not c:IsFaceup() then return false end
 local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil,c,tp)
 local pg=aux.GetMustBeMaterialGroup(tp,g,tp,c,g,REASON_XYZ)
 return #g>0 and #pg<=1 and g:Includes(pg)
end
function s.proctg(e,tp,eg,ep,ev,re,r,rp,chk,c)
 local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil,c,tp)
 local pg=aux.GetMustBeMaterialGroup(tp,g,tp,c,g,REASON_XYZ)
 if #pg>1 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
 local tc=(#pg==1 and pg:GetFirst()) or g:Select(tp,1,1,nil):GetFirst()
 if not tc or not g:IsContains(tc) then return false end
 e:SetLabelObject(tc)
 return true
end
function s.procop(e,tp,eg,ep,ev,re,r,rp,c)
 local tc=e:GetLabelObject()
 c:SetMaterial(tc)
 Duel.Overlay(c,tc)
end
function s.costfilter(c)
 return not c:IsCode(dream) or c:IsType(TYPE_PENDULUM)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=c:GetOverlayGroup():Filter(s.costfilter,nil)
 if chk==0 then return #g>0 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if tc:IsCode(dream) then Duel.SendtoExtraP(tc,tp,REASON_COST)
 else Duel.SendtoGrave(tc,REASON_COST) end
end
function s.thfilter(c)
 return c:IsSetCard(SET_NEMLERIA) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
