--The Ultimate Kid
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SUMMON_PROC)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetCountLimit(1)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCost(s.cost)
 e2:SetTarget(s.target)
 e2:SetOperation(s.operation)
 c:RegisterEffect(e2)
end
function s.matfilter(mc,tp)
 if not (mc and mc:IsFaceup() and mc:IsControler(tp) and mc:IsLocation(LOCATION_MZONE)) then return false end
 local pg=aux.GetMustBeMaterialGroup(tp,Group.FromCards(mc),tp,nil,nil,REASON_XYZ)
 return #pg==0 or (#pg==1 and pg:IsContains(mc))
end
function s.spfilter(c,e,tp,xc,mc)
 if not (c:IsType(TYPE_XYZ) and c:IsSetCard(0x707) and mc:IsCanBeXyzMaterial(c,tp) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)) then return false end
 for _,code in ipairs(xc.listed_names or {}) do if c:IsCode(code) then return true end end
 return false
end
function s.exfilter(c,e,tp,mc)
 return c:IsType(TYPE_XYZ) and c:IsSetCard(0x70e) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,mc)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local mc=e:GetHandler()
 if chk==0 then return s.matfilter(mc,tp) and Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mc) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local g=Duel.SelectMatchingCard(tp,s.exfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mc)
 Duel.ConfirmCards(1-tp,g)
 e:SetLabelObject(g:GetFirst())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp)
 local mc,ec=e:GetHandler(),e:GetLabelObject()
 if not mc:IsRelateToEffect(e) or not s.matfilter(mc,tp) or mc:IsImmuneToEffect(e) or not ec then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,ec,mc):GetFirst()
 if not sc then return end
 sc:SetMaterial(Group.FromCards(mc))
 Duel.Overlay(sc,mc)
 if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
