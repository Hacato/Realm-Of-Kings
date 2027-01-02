--Mannadium Vicious-Heart
local s,id=GetID()
local CONTACT=SUMMON_TYPE_SPECIAL|0x101
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,99,s.matfilter,1,99,nil,nil,nil,s.matgroup)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_EXTRA)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 e1:SetValue(CONTACT)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e2:SetCode(EFFECT_SPSUMMON_CONDITION)
 e2:SetValue(function(e,se,sp,st) return (st&SUMMON_TYPE_SYNCHRO)==SUMMON_TYPE_SYNCHRO or st==CONTACT end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_UPDATE_ATTACK)
 e3:SetValue(function(e) return Duel.GetMatchingGroupCount(s.leveltwo,e:GetHandlerPlayer(),LOCATION_GRAVE,0,nil)*500 end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_DESTROYED)
 e4:SetCondition(function(e) local c=e:GetHandler() return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsLocation(LOCATION_GRAVE) end)
 e4:SetOperation(s.regop)
 c:RegisterEffect(e4)
end
s.listed_series={SET_MANNADIUM,SET_VISAS}
s.listed_names={65815684}
function s.matfilter(c,sc,st,tp) return c:IsSetCard(SET_MANNADIUM,sc,st,tp) or c:IsSetCard(SET_VISAS,sc,st,tp) end
function s.matgroup(g,sc,tp)
 return g:FilterCount(Card.IsSetCard,nil,SET_MANNADIUM,sc,SUMMON_TYPE_SYNCHRO|MATERIAL_SYNCHRO,tp)==#g or (#g==1 and g:GetFirst():IsSetCard(SET_VISAS,sc,SUMMON_TYPE_SYNCHRO|MATERIAL_SYNCHRO,tp))
end
function s.relfilter(c)
 return c:IsReleasable() and (c:IsCode(65815684) or c:IsSetCard(SET_MANNADIUM))
end
function s.relgroup(g,e,tp)
 return g:IsExists(Card.IsCode,1,nil,65815684) and g:IsExists(Card.IsSetCard,1,nil,SET_MANNADIUM)
  and Duel.GetLocationCountFromEx(tp,tp,g,e:GetHandler())>0
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.relfilter,tp,LOCATION_MZONE,0,nil)
 return aux.SelectUnselectGroup(g,e,tp,2,2,s.relgroup,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.relfilter,tp,LOCATION_MZONE,0,nil)
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.relgroup,1,tp,HINTMSG_RELEASE,nil,nil,true)
 if #sg~=2 then return false end
 sg:KeepAlive()
 e:SetLabelObject(sg)
 return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 Duel.Release(g,REASON_COST)
 g:DeleteGroup()
end
function s.leveltwo(c) return c:IsLevel(2) and c:IsType(TYPE_TUNER) end
function s.revfilter(c,e,tp) return s.leveltwo(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.regop(e,tp)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e1:SetCountLimit(1)
 e1:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e1:SetOperation(s.revop)
 e1:SetReset(RESET_PHASE|PHASE_STANDBY|RESET_SELF_TURN)
 Duel.RegisterEffect(e1,tp)
end
function s.revop(e,tp)
 local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if ct<=0 then return end
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ct=1 end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.revfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,math.min(ct,#g),function(g) return g:CheckDifferentProperty(Card.GetCode) end,1,tp,HINTMSG_SPSUMMON)
 if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
end
